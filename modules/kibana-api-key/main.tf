terraform {
  required_providers {
    elasticstack = {
      source  = "elastic/elasticstack"
      version = "~> 0.8"
    }
  }
}

resource "elasticstack_elasticsearch_security_api_key" "this" {  
  name             = var.name
  role_descriptors = jsonencode(var.role_descriptors) 
  metadata = jsonencode({
    created_by = "terraform"
  })
}

output "api_key_id" {
  value = elasticstack_elasticsearch_security_api_key.this.id
}

output "api_key_value" {
  value     = elasticstack_elasticsearch_security_api_key.this.api_key
  sensitive = true
}