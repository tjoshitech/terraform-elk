resource "null_resource" "wait_for_kibana" {
  depends_on = [docker_container.kibana]

  provisioner "local-exec" {
    command = <<EOT
      for i in {1..30}; do
        curl -s http://localhost:5601/api/status | grep "statusCode" && exit 0
        echo "Waiting for Kibana..."
        sleep 5
      done
      echo "Kibana did not become ready in time" && exit 1
    EOT
  }
}

resource "elasticstack_kibana_alerting_rule" "logs_error_alert_new" {
  depends_on = [null_resource.wait_for_kibana]
  name        = "logs_error_alert_new"
  consumer    = "alerts"
  notify_when = "onActiveAlert"
  params = jsonencode({
    aggType             = "avg"
    groupBy             = "top"
    termSize            = 10
    timeWindowSize      = 10
    timeWindowUnit      = "s"
    threshold           = [10]
    thresholdComparator = ">"
    index               = ["test-index"]
    timeField           = "@timestamp"
    aggField            = "version"
    termField           = "name"
  })
  rule_type_id = ".index-threshold"
  interval     = "1m"
  enabled      = true
}