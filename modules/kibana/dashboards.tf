terraform {
  required_providers {
    elasticstack = {
      source  = "elastic/elasticstack"
      version = "~> 0.8"
    }
  }
}

resource "elasticstack_kibana_import_saved_objects" "settings" {
  overwrite     = true
  file_contents = file("${path.module}/metricsdash.json")
}