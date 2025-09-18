# WAF Web ACL
resource "aws_wafv2_web_acl" "api_waf" {
  name  = "hello-api-waf"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "block-invalid-name"
    priority = 1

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

    action {
      block {
        custom_response {
          response_code            = 403
          custom_response_body_key = "invalid_name_error"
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
      status = 403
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
