# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an AWS infrastructure project that implements a serverless API with WAF protection. The architecture consists of:

- **Lambda Function (Go)**: Processes JSON requests with a `name` field and returns `Hello {name}` responses
- **API Gateway**: RESTful API exposing a `/hello` POST endpoint
- **AWS WAF**: Web Application Firewall that blocks requests where `name="invalid"` and returns structured error responses

## Project Structure

```
.
├── lambda/          # Go Lambda function source code
│   ├── main.go      # Lambda handler implementation
│   ├── go.mod       # Go module dependencies
│   └── bootstrap    # Compiled binary (generated)
├── terraform/       # Infrastructure as Code
│   ├── main.tf      # Lambda function and IAM configuration
│   ├── api_gateway.tf # API Gateway resources and deployment
│   └── waf.tf       # WAF rules and custom error responses
└── Makefile        # Build automation
```

## Build and Development Commands

All commands should be run from the project root:

- **`make build`** - Compiles Go Lambda function for Linux (creates `lambda/bootstrap`)
- **`make clean`** - Removes build artifacts (`lambda/bootstrap`, `terraform/lambda_function.zip`)
- **`make fmt`** - Formats Terraform files using `terraform fmt`
- **`make validate`** - Builds Lambda function and validates Terraform configuration
- **`make plan`** - Shows Terraform execution plan
- **`make all`** - Runs clean, build, fmt, and validate in sequence

## Architecture Details

### Lambda Function
- **Runtime**: `provided.al2023` (custom Go runtime)
- **Handler**: Processes `events.APIGatewayProxyRequest`
- **Input**: JSON with `name` field
- **Output**: JSON with `message` field containing `Hello {name}`

### WAF Configuration
- **Scope**: Regional (required for API Gateway integration)
- **Rule**: Blocks requests containing `"name":"invalid"` in request body
- **Custom Response**: Returns HTTP 403 with structured error following this TypeScript interface:

```typescript
interface ErrorResponse {
  status: number;
  error: {
    message: string;
    detail: unknown;
    code: number;
    request_id: string;
    method: string;
    location: string;
  };
}
```

### API Gateway
- **Type**: REST API with Regional endpoint configuration
- **Integration**: Lambda Proxy integration (`AWS_PROXY`)
- **Stage**: `prod` stage for production deployment
- **Endpoint**: `POST /hello`

## Infrastructure Dependencies

- Terraform configuration requires AWS provider `~> 6.0`
- Lambda function depends on `github.com/aws/aws-lambda-go v1.49.0`
- WAF Web ACL must be associated with API Gateway stage (not deployment)
- Lambda permissions explicitly allow API Gateway invocation

## Critical Implementation Notes

- Lambda binary must be named `bootstrap` for custom runtime
- WAF rule uses `CONTAINS` match on exact JSON string `"name":"invalid"`
- API Gateway stage is separate from deployment resource to avoid deprecation warnings
- Cross-compilation targets `GOOS=linux GOARCH=amd64` for AWS Lambda environment