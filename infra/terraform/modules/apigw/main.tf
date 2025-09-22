resource "aws_apigatewayv2_api" "http" {
  name          = "${var.name}-api"
  protocol_type = "HTTP"
}

# Authorizer JWT (Cognito u otro emisor compatible)
resource "aws_apigatewayv2_authorizer" "jwt" {
  api_id           = aws_apigatewayv2_api.http.id
  name             = "jwt-authorizer"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]
  jwt_configuration {
    audience = var.jwt_audience
    issuer   = var.jwt_issuer
  }
}

# Nota: Las rutas/integ. pueden importarse con OpenAPI. Este módulo expone el API y el authorizer.

output "apigw_id" { value = aws_apigatewayv2_api.http.id }
output "apigw_endpoint" { value = aws_apigatewayv2_api.http.api_endpoint }
output "authorizer_id" { value = aws_apigatewayv2_authorizer.jwt.id }
