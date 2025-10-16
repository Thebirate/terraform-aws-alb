variable "project_name" {
  description = "The name of the project, used for resource naming."
  type        = string
}

variable "environment" {
  description = "The deployment environment (e.g., dev, prod)."
  type        = string
}

# Network Configuration
variable "vpc_id" {
  description = "The VPC ID where the ALB will be deployed."
  type        = string
}

variable "subnet_ids" {
  description = "A list of subnet IDs to attach to the ALB. Must be in at least 2 availability zones."
  type        = list(string)
}

variable "internal" {
  description = "Whether the load balancer is internal or internet-facing."
  type        = bool
  default     = false
}

variable "allowed_cidr_blocks" {
  description = "List of CIDR blocks allowed to access the ALB."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# ALB Configuration
variable "enable_deletion_protection" {
  description = "Enable deletion protection for the ALB."
  type        = bool
  default     = false
}

variable "enable_http2" {
  description = "Enable HTTP/2 for the ALB."
  type        = bool
  default     = true
}

variable "access_logs_bucket" {
  description = "The S3 bucket name for ALB access logs. If not provided, access logs are disabled."
  type        = string
  default     = null
}

variable "access_logs_prefix" {
  description = "The S3 bucket prefix for ALB access logs."
  type        = string
  default     = "alb-logs"
}

# Target Group Configuration
variable "target_port" {
  description = "The port on which targets receive traffic."
  type        = number
  default     = 80
}

variable "target_protocol" {
  description = "The protocol to use for routing traffic to the targets."
  type        = string
  default     = "HTTP"
}

variable "target_type" {
  description = "The type of target (instance, ip, lambda, or alb)."
  type        = string
  default     = "instance"
}

variable "deregistration_delay" {
  description = "The amount of time for Elastic Load Balancing to wait before changing the state of a deregistering target from draining to unused."
  type        = number
  default     = 300
}

# Health Check Configuration
variable "health_check_enabled" {
  description = "Whether health checks are enabled."
  type        = bool
  default     = true
}

variable "health_check_healthy_threshold" {
  description = "The number of consecutive health checks successes required before considering an unhealthy target healthy."
  type        = number
  default     = 3
}

variable "health_check_unhealthy_threshold" {
  description = "The number of consecutive health check failures required before considering a target unhealthy."
  type        = number
  default     = 3
}

variable "health_check_timeout" {
  description = "The amount of time, in seconds, during which no response means a failed health check."
  type        = number
  default     = 5
}

variable "health_check_interval" {
  description = "The approximate amount of time, in seconds, between health checks of an individual target."
  type        = number
  default     = 30
}

variable "health_check_path" {
  description = "The destination for health checks on the targets."
  type        = string
  default     = "/"
}

variable "health_check_protocol" {
  description = "The protocol to use for health checks."
  type        = string
  default     = "HTTP"
}

variable "health_check_matcher" {
  description = "The HTTP codes to use when checking for a successful response from a target."
  type        = string
  default     = "200-299"
}

# Stickiness Configuration
variable "enable_stickiness" {
  description = "Whether to enable sticky sessions."
  type        = bool
  default     = false
}

variable "stickiness_type" {
  description = "The type of sticky sessions (lb_cookie or app_cookie)."
  type        = string
  default     = "lb_cookie"
}

variable "stickiness_cookie_duration" {
  description = "The time period, in seconds, during which requests from a client should be routed to the same target."
  type        = number
  default     = 86400
}

# HTTPS/SSL Configuration
variable "enable_https" {
  description = "Whether to create an HTTPS listener."
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "The ARN of the default SSL server certificate. Required if enable_https is true."
  type        = string
  default     = null
}

variable "ssl_policy" {
  description = "The name of the SSL policy for the listener."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "redirect_http_to_https" {
  description = "Whether to redirect HTTP traffic to HTTPS."
  type        = bool
  default     = true
}

variable "additional_certificate_arns" {
  description = "List of additional SSL certificate ARNs to attach to the HTTPS listener."
  type        = list(string)
  default     = []
}

# Tags
variable "additional_tags" {
  description = "Additional tags to apply to ALB resources."
  type        = map(string)
  default     = {}
}

