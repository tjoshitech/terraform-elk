resource "elasticstack_elasticsearch_index_lifecycle" "acme_logs_retention" {
  depends_on = [null_resource.wait_for_kibana] # wait for Kibana to be ready
  name = "acme_logs_retention"

  hot {
    min_age = "1h"
    set_priority {
      priority = 0
    }
    rollover {
      max_size = "100MB"
    }
    readonly {}
  }
  delete {
    min_age = "30d"
    delete {}
  }
}

## cpu usage alert

resource "elasticstack_kibana_alerting_rule" "cpu_alert" {
  depends_on = [null_resource.wait_for_kibana] # wait for Kibana to be ready
  name        = "cpu_usage_alert"
  consumer    = "alerts"
  interval    = "1m"
  enabled     = true
  notify_when = "onActiveAlert"
  rule_type_id = ".index-threshold"

  params = jsonencode({
    index               = ["metricbeat-*"]
    timeField           = "@timestamp"
    aggType             = "max"
    aggField            = "system.cpu.total.pct"
    threshold           = [0.8]
    thresholdComparator = ">"
    groupBy             = "all"
    timeWindowSize      = 5
    timeWindowUnit      = "m"
  })
}

## Acme logs alert

resource "elasticstack_kibana_alerting_rule" "logs_error_alert_acme" {
  depends_on = [null_resource.wait_for_kibana]
  name        = "logs_error_alert_acme"
  consumer    = "alerts"
  notify_when = "onActiveAlert"
  params = jsonencode({
    timeWindowSize      = 5
    timeWindowUnit      = "m"
    threshold           = [0]
    thresholdComparator = ">"
    timeField           = "@timestamp"
    index               = ["FROM logs-acme-*"]
    esQuery             = jsonencode({  query = {  term = { level = { value = "error" }  }  }  })
    size                = 0
  })
  rule_type_id = ".es-query"
  interval     = "10m"
  enabled      = true
}

# Test ilm
resource "elasticstack_elasticsearch_index_lifecycle" "my_ilm" {
  depends_on = [null_resource.wait_for_kibana] # wait for Kibana to be ready
  name = "my_ilm_policy"

  hot {
    min_age = "1h"
    set_priority {
      priority = 0
    }
    rollover {
      max_age = "1d"
    }
    readonly {}
  }
  delete {
    min_age = "2d"
    delete {}
  }
}

