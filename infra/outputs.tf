output "report_url" {
  description = "Where the report web page is served"
  value       = "http://localhost:${var.report_port}"
}

output "student_id_last4" {
  description = "Last four digits of the student ID"
  value       = var.student_id_last4
}
