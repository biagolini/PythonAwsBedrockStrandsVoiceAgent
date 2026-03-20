# AutoBot — Voice-Powered Used Car Sales Assistant

This repository is the companion code for my blog post on building real-time voice agents with the Strands Agents SDK and Amazon Nova Sonic. Read the full article on [Medium](https://medium.com/@biagolini).

## What is AutoBot?

A real-time voice assistant that helps customers find and express interest in used cars through natural conversation. Built with the [Strands Agents SDK](https://strandsagents.com/) and [Amazon Nova Sonic](https://docs.aws.amazon.com/nova/latest/nova2-userguide/what-is-nova-sonic.html).

The agent greets the customer, understands natural language descriptions of car preferences (body type, brand, budget, mileage, color), queries a used car inventory in DynamoDB, recommends matching vehicles, and captures customer interest — all through speech.

## Architecture

```
[User Microphone]
       │
       ▼
  BidiAudioIO (input)
       │
       ▼
  BidiAgent (Amazon Nova Sonic)
       │
       ├── Tool: search_cars          → DynamoDB Cars table (query by body type)
       ├── Tool: get_all_cars         → DynamoDB Cars table (full scan)
       ├── Tool: register_interest    → DynamoDB Interests table (create lead)
       └── Tool: stop_conversation    → End session
       │
       ▼
  BidiAudioIO (output) + BidiTextIO (transcript)
       │
       ▼
[User Speakers]
```

The model itself acts as the semantic matching layer — it receives car data from DynamoDB and uses its own reasoning to match customer descriptions (e.g., "something reliable with low miles under 20k") to the right listings. No vector database or embedding infrastructure needed for a ~30-item inventory.

## Project Structure

```
.
├── agent/
│   ├── main.py                     # Entry point, agent lifecycle, greeting
│   ├── config.py                   # AWS resource names and region
│   ├── system_prompt.md            # Agent persona and behavior (editable)
│   ├── requirements.txt            # Python dependencies
│   └── tools/
│       ├── cars.py                 # DynamoDB operations (search, list)
│       └── interests.py            # DynamoDB operation (register interest)
├── terraform/
│   ├── module/
│   │   ├── aws_dynamodb.tf         # Cars table + GSI, Interests table
│   │   ├── aws_iam.tf             # Agent IAM user and policy
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   ├── environments/
│   │   └── dev/
│   │       ├── config.tf           # Backend (S3), provider, tags
│   │       ├── main.tf             # Module invocation
│   │       └── backend.hcl.example # Backend config template
│   └── seed/
│       └── seed_cars.sh            # Populate inventory with ~30 cars
└── docs/                           # Project documentation
    ├── 01-project-overview.md
    ├── 02-architecture.md
    └── 03-demo-conversation.md
```

## Prerequisites

- Python 3.12+
- Terraform >= 1.0
- AWS CLI configured with a profile that has access to Bedrock and DynamoDB
- Nova Sonic model access enabled in [Amazon Bedrock console](https://docs.aws.amazon.com/bedrock/latest/userguide/model-access-modify.html) (us-east-1)
- macOS: `brew install portaudio`
- Microphone + headphones (required to prevent audio feedback)

## Getting Started

### 1. Deploy Infrastructure

```bash
cd terraform/environments/dev
cp backend.hcl.example backend.hcl
```

Edit `backend.hcl` with your S3 state bucket details:

```hcl
bucket  = "your-terraform-state-bucket"
key     = "autobot-strands/dev/terraform.tfstate"
region  = "us-east-1"
profile = "your-aws-profile"
```

Then deploy:

```bash
export AWS_PROFILE=your-aws-profile
terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply "tfplan"
```

### 2. Seed Car Inventory

```bash
cd terraform/seed
export AWS_PROFILE=your-aws-profile
./seed_cars.sh
```

### 3. Run the Agent

```bash
cd agent
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

export AWS_PROFILE=your-aws-profile
python main.py
```

Speak into your microphone. Try: "I'm looking for a family car, maybe a minivan."

### Language Support

The agent supports multiple languages via the `--language` flag. By default, the conversation starts in English:

```bash
python main.py                       # English (default)
python main.py --language spanish    # Spanish
python main.py --language portuguese # Portuguese
python main.py --language french     # French
python main.py --language italian    # Italian
python main.py --language german     # German
python main.py --language hindi      # Hindi
```

These are the languages [supported by Amazon Nova Sonic](https://docs.aws.amazon.com/nova/latest/nova2-userguide/sonic-language-support.html).

## Example Interactions

- **Body type**: "I need a minivan for my family" → Honda Odyssey, Toyota Sienna
- **Vague description**: "Something reliable for commuting, under 20 thousand" → Toyota Corolla, Honda Civic
- **No match + wish list**: "I want a blue RAV4 under 25k" → Saves ideal car description for future follow-up

See [docs/03-demo-conversation.md](docs/03-demo-conversation.md) for full conversation examples.

## Customizing the Agent

Edit `agent/system_prompt.md` to change the agent's personality, behavior, and conversation flow — no Python knowledge required.

## AWS Resources

| Service | Resource | Purpose |
|---------|----------|---------|
| Amazon Bedrock | Nova Sonic (us-east-1) | Real-time speech-to-speech model |
| Amazon DynamoDB | Cars table + GSI | Used car inventory (available/unavailable) |
| Amazon DynamoDB | Interests table | Customer leads and wish lists |
| AWS IAM | Agent user + policy | Least-privilege access (Bedrock + DynamoDB) |

## Contributing

Contributions are welcome. Feel free to open issues or submit pull requests.

## License

This project is licensed under the MIT License.
