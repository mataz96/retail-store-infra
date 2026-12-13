output "waf_acl_arn" {
  description = "ARN of the WAFv2 Web ACL (attached to ALB Ingress via annotation)"
  value       = aws_wafv2_web_acl.main.arn
}