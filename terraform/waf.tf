# WAF Web ACL
resource "aws_wafv2_web_acl" "api_waf" {
  name  = "hello-api-waf"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "allow-options-requests"
    priority = 1

    statement {
      byte_match_statement {
        search_string = "OPTIONS"
        field_to_match {
          method {}
        }
        text_transformation {
          priority = 0
          type     = "NONE"
        }
        positional_constraint = "EXACTLY"
      }
    }

    action {
      allow {}
    }

    visibility_config {
      cloudwatch_metrics_enabled = false
      metric_name                = "AllowOptionsRule"
      sampled_requests_enabled   = false
    }
  }

  rule {
    name     = "block-invalid-name"
    priority = 2

    statement {
      and_statement {
        statement {
          byte_match_statement {
            search_string = "POST"
            field_to_match {
              method {}
            }
            text_transformation {
              priority = 0
              type     = "NONE"
            }
            positional_constraint = "EXACTLY"
          }
        }
        statement {
          byte_match_statement {
            search_string = "invalid"
            field_to_match {
              body {
                oversize_handling = "CONTINUE"
              }
            }
            text_transformation {
              priority = 0
              type     = "NONE"
            }
            positional_constraint = "CONTAINS"
          }
        }
      }
    }

    action {
      block {
        custom_response {
          response_code            = 400
          custom_response_body_key = "invalid_name_error"
          response_header {
            name  = "Access-Control-Allow-Origin"
            value = "*"
          }
          response_header {
            name  = "Access-Control-Allow-Methods"
            value = "GET, POST, PUT, DELETE, OPTIONS"
          }
          response_header {
            name  = "Access-Control-Allow-Headers"
            value = "Content-Type, Authorization, X-Requested-With"
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = false
      metric_name                = "BlockInvalidNameRule"
      sampled_requests_enabled   = false
    }
  }

  custom_response_body {
    key = "invalid_name_error"
    content = jsonencode({
      status = 400
      error = {
        message    = "Invalid name provided"
        detail     = "The name 'invalid' is not allowed"
        code       = 4001
        request_id = "waf-blocked-request"
        method     = "POST"
        location   = "/hello"
      }
    })
    content_type = "APPLICATION_JSON"
  }

  visibility_config {
    cloudwatch_metrics_enabled = false
    metric_name                = "HelloApiWAF"
    sampled_requests_enabled   = false
  }
}

# Associate WAF with API Gateway
resource "aws_wafv2_web_acl_association" "api_waf_association" {
  resource_arn = aws_api_gateway_stage.api_stage.arn
  web_acl_arn  = aws_wafv2_web_acl.api_waf.arn
}

# Output WAF Web ACL ARN
output "waf_web_acl_arn" {
  description = "ARN of the WAF Web ACL"
  value       = aws_wafv2_web_acl.api_waf.arn
}
