resource "google_monitoring_notification_channel" "sre_email" {
  project      = var.project_id
  display_name = "${var.name_prefix} SRE Alert Email"
  type         = "email"

  labels = {
    email_address = var.alert_email
  }
}

resource "google_monitoring_alert_policy" "pod_restarts" {
  project      = var.project_id
  display_name = "[${var.name_prefix}] GKE Container Restart Spike"
  combiner     = "OR"

  conditions {
    display_name = "Container restart count > 3 in 5m"

    condition_threshold {
      filter          = "resource.type = \"k8s_container\" AND resource.labels.cluster_name = \"${var.cluster_name}\" AND metric.type = \"kubernetes.io/container/restart_count\""
      comparison      = "COMPARISON_GT"
      threshold_value = 3
      duration        = "300s"

      aggregations {
        alignment_period   = "300s"
        per_series_aligner = "ALIGN_DELTA"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.sre_email.id]

  alert_strategy {
    auto_close = "1800s"
  }
}

resource "google_monitoring_alert_policy" "node_cpu_high" {
  project      = var.project_id
  display_name = "[${var.name_prefix}] GKE Node CPU Utilization > 80%"
  combiner     = "OR"

  conditions {
    display_name = "Node CPU utilization > 80% for 5m"

    condition_threshold {
      filter          = "resource.type = \"k8s_node\" AND resource.labels.cluster_name = \"${var.cluster_name}\" AND metric.type = \"kubernetes.io/node/cpu/allocatable_utilization\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0.80
      duration        = "300s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.sre_email.id]

  alert_strategy {
    auto_close = "1800s"
  }
}
