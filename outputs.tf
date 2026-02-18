############################
# 4. Outputs
############################
output "elastic_password" {
  value     = random_password.es_password.result
  sensitive = true
}

output "es_url" {
  value = "http://localhost:9200"
}


##############################
# Kibana URL
##############################
output "kibana_url" {
  value = "http://localhost:5601"
}

##############################
# ILM Policy Name
##############################
output "ilm_policy_name" {
  value = elasticstack_elasticsearch_index_lifecycle.acme_logs_retention.name
}

##############################
# Index Template Name
##############################
output "index_template_name" {
  value = elasticstack_elasticsearch_index_template.acme_logs_template.name
}

##############################
# Kibana Alert Rule IDs
##############################
output "alert_rule_ids" {
  value = [
    elasticstack_kibana_alerting_rule.logs_error_alert_new.id,
    elasticstack_kibana_alerting_rule.logs_error_alert_acme.id
  ]
}