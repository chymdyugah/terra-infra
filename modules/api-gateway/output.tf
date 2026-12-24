output "api_id" {
  value = aws_apigatewayv2_api.apigw.id
}

output "api_endpoint" {
  value = aws_apigatewayv2_stage.apigw_stage.invoke_url
}

output "routes" {
  value = aws_apigatewayv2_route.routes
}