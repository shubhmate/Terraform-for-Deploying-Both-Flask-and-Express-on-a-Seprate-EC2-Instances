terraform {
  backend "s3" {
    bucket         = "s3-for-flask-and-express-on-a-single-ec2-instance" # Replace with your bucket
    key            = "deploy/flask-express-seprate-instences/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock" # Optional, for state locking
  }
}