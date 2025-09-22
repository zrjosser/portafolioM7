name = "micropay-dev"
aws_region = "us-east-1"
# aws_access_key = "..."
# aws_secret_key = "..."

vpc_cidr = "10.1.0.0/16"
azs = ["us-east-1a", "us-east-1b"]

apigw_domain_name = null
jwt_issuer = "https://cognito-idp.us-east-1.amazonaws.com/<user-pool-id>"
jwt_audience = ["micropay-clients"]
