terraform {
  backend "s3" {
    bucket       = "maxweather-tfstate"
    key          = "env/production/terraform.tfstate"
    region       = "ap-southeast-1"
    use_lockfile = true
    encrypt      = true
  }
}