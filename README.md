# Terraform AWS ALB Module

This Terraform module creates an AWS Application Load Balancer (ALB) with target groups, listeners, security groups, and comprehensive configuration options for HTTP/HTTPS traffic routing.

## Features

- Application Load Balancer with configurable internal/external access
- Automatic security group creation with customizable rules
- HTTP and HTTPS listeners
- Flexible target group configuration
- Advanced health check configuration
- Session stickiness support
- SSL/TLS termination with multiple certificates
- HTTP to HTTPS redirection
- Access logging to S3
- Cross-zone load balancing

## Usage

### Basic HTTP ALB

```hcl
module "alb" {
  source = "github.com/your_github_username/terraform-aws-alb"

  project_name = "my-app"
  environment  = "production"

  # Network configuration
  vpc_id     = "vpc-12345678"
  subnet_ids = ["subnet-1a", "subnet-1b", "subnet-1c"]

  # Target group configuration
  target_port     = 80
  target_protocol = "HTTP"
  target_type     = "instance"

  # Health check
  health_check_path     = "/health"
  health_check_interval = 30
  health_check_timeout  = 5
}
```

### ALB with HTTPS and SSL Certificate

```hcl
module "alb_https" {
  source = "github.com/your_github_username/terraform-aws-alb"

  project_name = "my-app"
  environment  = "production"

  # Network configuration
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids

  # HTTPS configuration
  enable_https          = true
  certificate_arn       = "arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012"
  redirect_http_to_https = true
  ssl_policy            = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  # Target group configuration
  target_port     = 8080
  target_protocol = "HTTP"
  target_type     = "instance"

  # Advanced health check
  health_check_path               = "/api/health"
  health_check_interval           = 30
  health_check_timeout            = 5
  health_check_healthy_threshold  = 2
  health_check_unhealthy_threshold = 3
  health_check_matcher            = "200,201"

  # Enable sticky sessions
  enable_stickiness          = true
  stickiness_cookie_duration = 3600

  additional_tags = {
    Tier = "Web"
  }
}
```

### Internal ALB for Microservices

```hcl
module "internal_alb" {
  source = "github.com/your_github_username/terraform-aws-alb"

  project_name = "my-app"
  environment  = "production"

  # Internal ALB (not internet-facing)
  internal   = true
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  # Restrict access to specific CIDR blocks
  allowed_cidr_blocks = ["10.0.0.0/16"]

  # Target configuration for containers
  target_port     = 3000
  target_protocol = "HTTP"
  target_type     = "ip"  # For ECS Fargate or IP-based targets

  # Health check for microservice
  health_check_path     = "/health"
  health_check_interval = 15
  health_check_timeout  = 3

  # Faster deregistration for containerized apps
  deregistration_delay = 30
}
```

### ALB with Access Logging

```hcl
resource "aws_s3_bucket" "alb_logs" {
  bucket = "my-app-alb-logs"
}

resource "aws_s3_bucket_policy" "alb_logs" {
  bucket = aws_s3_bucket.alb_logs.id
  policy = data.aws_iam_policy_document.alb_logs.json
}

module "alb_with_logging" {
  source = "github.com/your_github_username/terraform-aws-alb"

  project_name = "my-app"
  environment  = "production"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids

  # Enable access logging
  access_logs_bucket = aws_s3_bucket.alb_logs.id
  access_logs_prefix = "alb-logs"

  # Other configuration...
  target_port = 80
}
```

### Complete Example with Auto Scaling Group

```hcl
module "vpc" {
  source = "github.com/your_github_username/terraform-aws-vpc"
  # ... VPC configuration ...
}

module "alb" {
  source = "github.com/your_github_username/terraform-aws-alb"

  project_name = "my-app"
  environment  = "production"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids

  enable_https           = true
  certificate_arn        = var.certificate_arn
  redirect_http_to_https = true

  target_port     = 80
  target_protocol = "HTTP"

  health_check_path = "/health"

  enable_deletion_protection = true
}

module "asg" {
  source = "github.com/your_github_username/terraform-aws-autoscaling"

  project_name = "my-app"
  environment  = "production"

  # Attach to ALB target group
  target_group_arns = [module.alb.target_group_arn]
  
  # ... ASG configuration ...
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| aws | ~> 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_name | The name of the project, used for resource naming | `string` | n/a | yes |
| environment | The deployment environment (e.g., dev, prod) | `string` | n/a | yes |
| vpc_id | The VPC ID where the ALB will be deployed | `string` | n/a | yes |
| subnet_ids | A list of subnet IDs (minimum 2 AZs) | `list(string)` | n/a | yes |
| internal | Whether the load balancer is internal or internet-facing | `bool` | `false` | no |
| allowed_cidr_blocks | CIDR blocks allowed to access the ALB | `list(string)` | `["0.0.0.0/0"]` | no |
| enable_deletion_protection | Enable deletion protection for the ALB | `bool` | `false` | no |
| enable_http2 | Enable HTTP/2 for the ALB | `bool` | `true` | no |
| access_logs_bucket | S3 bucket for ALB access logs | `string` | `null` | no |
| access_logs_prefix | S3 bucket prefix for access logs | `string` | `"alb-logs"` | no |
| target_port | The port on which targets receive traffic | `number` | `80` | no |
| target_protocol | Protocol for routing traffic to targets | `string` | `"HTTP"` | no |
| target_type | Type of target (instance, ip, lambda, alb) | `string` | `"instance"` | no |
| deregistration_delay | Time before deregistering target (seconds) | `number` | `300` | no |
| health_check_enabled | Whether health checks are enabled | `bool` | `true` | no |
| health_check_healthy_threshold | Consecutive successful health checks needed | `number` | `3` | no |
| health_check_unhealthy_threshold | Consecutive failed health checks needed | `number` | `3` | no |
| health_check_timeout | Health check timeout (seconds) | `number` | `5` | no |
| health_check_interval | Time between health checks (seconds) | `number` | `30` | no |
| health_check_path | Health check path | `string` | `"/"` | no |
| health_check_protocol | Health check protocol | `string` | `"HTTP"` | no |
| health_check_matcher | HTTP response codes for successful health check | `string` | `"200-299"` | no |
| enable_stickiness | Enable sticky sessions | `bool` | `false` | no |
| stickiness_type | Type of sticky sessions (lb_cookie, app_cookie) | `string` | `"lb_cookie"` | no |
| stickiness_cookie_duration | Sticky session duration (seconds) | `number` | `86400` | no |
| enable_https | Create an HTTPS listener | `bool` | `false` | no |
| certificate_arn | ARN of SSL certificate (required if enable_https) | `string` | `null` | no |
| ssl_policy | SSL policy for the listener | `string` | `"ELBSecurityPolicy-TLS13-1-2-2021-06"` | no |
| redirect_http_to_https | Redirect HTTP to HTTPS | `bool` | `true` | no |
| additional_certificate_arns | Additional SSL certificate ARNs | `list(string)` | `[]` | no |
| additional_tags | Additional tags for resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| alb_id | The ID of the load balancer |
| alb_arn | The ARN of the load balancer |
| alb_arn_suffix | ARN suffix for CloudWatch Metrics |
| alb_dns_name | The DNS name of the load balancer |
| alb_zone_id | Hosted zone ID (for Route53 alias) |
| alb_security_group_id | Security group ID of the ALB |
| target_group_id | The ID of the target group |
| target_group_arn | The ARN of the target group |
| target_group_arn_suffix | ARN suffix for CloudWatch Metrics |
| target_group_name | The name of the target group |
| http_listener_arn | ARN of the HTTP listener |
| https_listener_arn | ARN of the HTTPS listener (if enabled) |

## Target Types

The module supports different target types:

- **instance**: Route traffic to EC2 instances (default)
- **ip**: Route traffic to IP addresses (for containers, Lambda)
- **lambda**: Route traffic to Lambda functions
- **alb**: Route traffic to another ALB

## Health Checks

Health checks ensure traffic is only routed to healthy targets:

```hcl
health_check_path               = "/health"
health_check_interval           = 30      # Check every 30 seconds
health_check_timeout            = 5       # Timeout after 5 seconds
health_check_healthy_threshold   = 3      # 3 consecutive successes = healthy
health_check_unhealthy_threshold = 3      # 3 consecutive failures = unhealthy
health_check_matcher            = "200"   # Accept only 200 status code
```

## SSL/TLS Configuration

### Recommended SSL Policies

- **ELBSecurityPolicy-TLS13-1-2-2021-06**: TLS 1.3 and 1.2 (recommended)
- **ELBSecurityPolicy-TLS-1-2-2017-01**: TLS 1.2 only
- **ELBSecurityPolicy-FS-1-2-Res-2020-10**: Forward Secrecy with TLS 1.2

### Multiple Certificates

Attach additional certificates for multiple domains:

```hcl
additional_certificate_arns = [
  "arn:aws:acm:us-east-1:123456789012:certificate/cert2",
  "arn:aws:acm:us-east-1:123456789012:certificate/cert3"
]
```

## Access Logging

Enable access logging to track requests:

1. Create an S3 bucket with proper permissions
2. Set up bucket policy to allow ALB to write logs
3. Configure the module:

```hcl
access_logs_bucket = "my-alb-logs-bucket"
access_logs_prefix = "production-alb"
```

## Best Practices

1. **Multi-AZ Deployment**: Always use subnets in at least 2 availability zones
2. **HTTPS**: Enable HTTPS for production environments
3. **Health Checks**: Configure appropriate health check paths
4. **Deletion Protection**: Enable for production ALBs
5. **Access Logs**: Enable for compliance and troubleshooting
6. **Security Groups**: Restrict `allowed_cidr_blocks` when possible
7. **Stickiness**: Only enable if your application requires it
8. **Deregistration Delay**: Reduce for containerized applications

## Cost Optimization

- **ALB Hourly Cost**: ~$0.0225/hour (~$16/month)
- **LCU Cost**: $0.008 per LCU-hour (varies by usage)
- **Data Transfer**: Standard AWS data transfer pricing
- **Access Logs**: S3 storage costs if enabled

## Monitoring

Key CloudWatch metrics to monitor:

- `TargetResponseTime`: Response time from targets
- `HealthyHostCount` / `UnHealthyHostCount`: Target health
- `RequestCount`: Number of requests
- `HTTPCode_Target_2XX_Count`: Successful responses
- `HTTPCode_Target_5XX_Count`: Server errors
- `HTTPCode_ELB_5XX_Count`: ALB errors

## Troubleshooting

- **502/503/504 errors**: Check target health and security groups
- **Connection timeout**: Verify security group rules between ALB and targets
- **Certificate errors**: Verify certificate ARN and SSL policy
- **Health check failures**: Check health check path and target response

## Integration with Route 53

Create an alias record pointing to the ALB:

```hcl
resource "aws_route53_record" "www" {
  zone_id = var.hosted_zone_id
  name    = "www.example.com"
  type    = "A"

  alias {
    name                   = module.alb.alb_dns_name
    zone_id                = module.alb.alb_zone_id
    evaluate_target_health = true
  }
}
```

