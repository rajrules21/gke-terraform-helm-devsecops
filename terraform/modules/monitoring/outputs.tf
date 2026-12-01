output "notification_channel_id" {
  value       = google_monitoring_notification_channel.sre_email.id
  description = "Cloud Monitoring email notification channel ID."
}

output "pod_restarts_policy_id" {
  value       = google_monitoring_alert_policy.pod_restarts.id
  description = "Alert policy ID for container restart spikes."
}
