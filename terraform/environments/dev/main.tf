module "autobot" {
  source = "../../module"

  project_name = "autobot-strands"
  environment  = "dev"

  providers = {
    aws = aws
  }
}
