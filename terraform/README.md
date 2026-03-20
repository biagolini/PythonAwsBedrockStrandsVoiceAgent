# AutoBot — Terraform Infrastructure

Manages all AWS resources for AutoBot using a module/environment separation.

## Structure

```
terraform/
├── module/                     # Reusable resource definitions
│   ├── aws_dynamodb.tf         # Cars table + body-type GSI, Interests table
│   ├── aws_iam.tf              # Agent IAM user + least-privilege policy
│   ├── variables.tf            # project_name, environment
│   ├── outputs.tf              # Table names, IAM user name
│   └── versions.tf             # AWS provider ~> 5.0, Terraform >= 1.0
├── environments/
│   └── dev/
│       ├── config.tf           # S3 backend, provider, default tags
│       ├── main.tf             # Module invocation
│       └── backend.hcl.example # Backend config template (copy to backend.hcl)
└── seed/
    └── seed_cars.sh            # Populates DynamoDB with ~30 used cars
```

## Resources Created

| Resource | Name Pattern | Purpose |
|----------|-------------|---------|
| DynamoDB Table | `{project}-cars-{env}` | Car inventory with `car_id` PK and `body-type-index` GSI |
| DynamoDB Table | `{project}-interests-{env}` | Customer interest records with `interest_id` PK |
| IAM User | `{project}-agent-{env}` | Dedicated user for the voice agent |
| IAM Policy | `{project}-agent-policy-{env}` | Bedrock invoke + DynamoDB read (cars) + DynamoDB write (interests) |

## Deploy

```bash
cd environments/dev
cp backend.hcl.example backend.hcl
# Edit backend.hcl with your S3 bucket and profile

export AWS_PROFILE=your-aws-profile
terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply "tfplan"
```

## Seed Data

After deploying, populate the car inventory:

```bash
cd seed
./seed_cars.sh --profile your-aws-profile
```

This inserts ~30 used cars across 6 body types (sedan, SUV, minivan, truck, hatchback, coupe). A few cars are marked as unavailable to verify the agent filters them out correctly.
