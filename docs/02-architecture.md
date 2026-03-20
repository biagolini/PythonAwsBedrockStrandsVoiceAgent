# Architecture — AutoBot

## High-Level Architecture

```
[User Microphone]
       │
       ▼
  BidiAudioIO (input)
       │
       ▼
  BidiAgent (Amazon Nova Sonic)
       │
       ├── Tool: search_cars          → DynamoDB Cars table (query by body type, available only)
       ├── Tool: get_all_cars         → DynamoDB Cars table (full scan, available only)
       ├── Tool: register_interest    → DynamoDB Interests table (create lead record)
       └── Tool: stop_conversation    → End session
       │
       ▼
  BidiAudioIO (output) + BidiTextIO (transcript)
       │
       ▼
[User Speakers]
```

## Components

### 1. Voice Agent (Python — local execution)

The agent runs locally on the developer's machine. It captures audio from the microphone, streams it to Amazon Nova Sonic via a bidirectional WebSocket, and plays the model's voice response through the speakers. Console output shows the text transcript for debugging.

**Framework:** Strands Agents SDK (`strands.experimental.bidi`)

**Key files:**

- `agent/main.py` — Entry point, agent lifecycle, greeting message
- `agent/system_prompt.md` — Agent persona and behavior (editable without code changes)
- `agent/config.py` — AWS resource names and region
- `agent/tools/cars.py` — Tools for querying the car inventory
- `agent/tools/interests.py` — Tool for registering customer interest

### 2. Amazon Nova Sonic (Speech-to-Speech Model)

Nova Sonic is the core of the voice interaction. It handles:

- Speech recognition (understanding what the customer says)
- Natural language understanding (interpreting preferences and intent)
- Reasoning and tool selection (deciding when to query inventory or register interest)
- Speech synthesis (responding with natural voice)

The model receives car data from tools and uses its own reasoning to match customer descriptions to the right listings. This is what allows imprecise queries like "something reliable with low miles" to correctly match a 2021 Toyota Corolla with 25,000 miles — the model does the semantic matching, not the database.

**Region:** us-east-1 (N. Virginia)
**Model ID:** amazon.nova-sonic-v1:0

### 3. Amazon DynamoDB (Inventory + Interests)

Two DynamoDB tables store the car inventory and customer interest records.

#### Cars Table

| Attribute | Type | Description |
|-----------|------|-------------|
| `car_id` | String (PK) | Unique identifier (e.g., `"toyota_corolla_2020_001"`) |
| `brand` | String | Manufacturer (Toyota, Honda, Ford, etc.) |
| `model` | String | Model name (Corolla, Civic, F-150, etc.) |
| `year` | Number | Model year |
| `body_type` | String | sedan, suv, minivan, truck, hatchback, coupe |
| `mileage` | Number | Odometer reading in miles |
| `price` | Number | Asking price in USD |
| `color` | String | Exterior color |
| `description` | String | Brief description of condition and features |
| `available` | String | `"yes"` or `"no"` (sold or pending release) |

**Global Secondary Index (GSI):** `body_type` — enables efficient queries when a customer asks for a specific type of vehicle.

**Access patterns:**

- `Query` by `body_type` using the GSI, with a filter on `available = "yes"`
- `Scan` all items with a filter on `available = "yes"` (approximately 30 items — fast and cheap)

#### Interests Table

| Attribute | Type | Description |
|-----------|------|-------------|
| `interest_id` | String (PK) | Random UUID generated at creation |
| `contact` | String | Phone number or email (optional — may be empty) |
| `car_ids` | List of Strings | Specific car IDs the customer is interested in |
| `ideal_car_description` | String | Free-text description of the customer's ideal car |
| `created_at` | String | ISO 8601 timestamp of when the interest was recorded |

**Access patterns:**

- `PutItem` — Create a new interest record during a conversation

This table has no GSI because it is write-only from the agent's perspective. The dealership team would query it separately (outside the scope of this POC).

**Billing:** Both tables use PAY_PER_REQUEST (on-demand), ideal for a POC with low and unpredictable traffic.

### 4. AWS IAM (Security)

A dedicated IAM user with least-privilege permissions:

- `bedrock:InvokeModel*` — Access to Nova Sonic
- `dynamodb:Scan`, `dynamodb:Query` — Read the cars inventory
- `dynamodb:PutItem` — Write interest records

Note: The agent has no permission to modify the cars table (no `UpdateItem`, `PutItem`, or `DeleteItem` on cars). The inventory is managed externally via the seed script.

### 5. Terraform (Infrastructure as Code)

All AWS resources are managed via Terraform with a module/environment separation:

```
terraform/
├── module/                    # Resource definitions
│   ├── aws_dynamodb.tf        # Cars table + GSI, Interests table
│   ├── aws_iam.tf             # Agent user and policy
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── environments/
│   └── dev/
│       ├── config.tf          # Backend (S3), provider, tags
│       └── main.tf            # Module invocation
└── seed/
    └── seed_cars.sh           # Populate inventory with ~30 used cars
```

## Data Flow

### Recommendation Flow

```
1. Customer speaks: "I'm looking for a family car, maybe a minivan"
2. Nova Sonic transcribes and understands intent
3. Model decides to call search_cars(body_type="minivan")
4. Tool queries DynamoDB Cars table (GSI on body_type, filtered to available only)
5. Model analyzes results and selects best matches
6. Model responds via voice: "I have a great option — a 2021 Honda Odyssey..."
7. Customer expresses interest
8. Model calls register_interest(contact="", car_ids=["honda_odyssey_2021_001"], ideal_car_description="")
9. DynamoDB Interests table stores the lead with a UUID and timestamp
```

### Interest Registration Flow

There are two ways a customer can express interest:

**Specific cars:** The customer likes one or more cars from the inventory. The agent captures the `car_ids` so the dealership knows exactly which listings to follow up on.

**Ideal car description:** The customer doesn't find exactly what they want, but describes their ideal car (e.g., "a blue SUV under $25,000 with less than 40,000 miles"). The agent captures this as free text so the dealership can notify the customer if a matching car becomes available later.

Both can be combined in a single interest record. Contact information is optional — the customer may choose not to share it.

### Why the Model Does the Matching (Not the Database)

With approximately 30 cars, returning the full inventory or a body-type-filtered subset is fast and cheap. The model then applies its reasoning to match customer preferences — this handles:

- Budget-based requests ("something under 20 thousand" → filters by price)
- Mileage preferences ("low mileage" → prioritizes cars under 30k miles)
- Vague descriptions ("something reliable for commuting" → suggests a Corolla or Civic)
- Combined criteria ("a red truck under 35k" → matches color + type + price)

This approach would not scale to thousands of listings, but for a POC inventory of approximately 30 cars it is simple, effective, and requires no embedding infrastructure.

## Infrastructure Cost (Estimated for POC)

| Service | Cost Driver | Estimated |
|---------|------------|-----------|
| Nova Sonic | Per-minute audio processing | ~$0.004/min |
| DynamoDB | On-demand read/write (2 tables) | < $1/month |
| S3 (tfstate) | Storage | < $0.01/month |
| IAM | Free | $0 |

Total estimated cost for development and testing: **< $5/month**
