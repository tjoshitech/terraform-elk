provider "docker" {}

############################
# 0. Check Docker is Installed
############################
resource "null_resource" "check_docker" {
  provisioner "local-exec" {
    command = "docker info > /dev/null 2>&1"
  }
}

resource "random_password" "es_password" {
  length           = 32
  special          = true
  override_special = "_%@"
}

provider "elasticstack" {
  elasticsearch {
    username  = "elastic"
    password  = random_password.es_password.result
    endpoints = ["http://localhost:9200"]
  }
    kibana {
    username  = "elastic" # user inside Kibana container
    password  = random_password.es_password.result # match what you set in container
    endpoints  = ["http://localhost:5601"]
  }
}

############################
# Create Docker Network
############################
resource "docker_network" "elastic_net" {
  name = "elastic-net"
}

############################
# 1. Volumes
############################
resource "docker_volume" "es_data" {
  name = "es_data"
}

resource "docker_volume" "kibana_data" {
  name = "kibana_data"
}

############################
# 2. Elasticsearch
############################
resource "docker_image" "elasticsearch" {
  name = "docker.elastic.co/elasticsearch/elasticsearch:8.19.0"
}

resource "docker_container" "elasticsearch" {
  depends_on = [null_resource.check_docker]

  name  = "elasticsearch"
  image = docker_image.elasticsearch.image_id

  ports {
    internal = 9200
    external = 9200
  }

  ports {
    internal = 9300
    external = 9300
  }

  env = [
    "ELASTIC_PASSWORD=${random_password.es_password.result}",
    "xpack.security.enabled=true",
    "xpack.security.http.ssl.enabled=false",
    "discovery.type=single-node",
    "ES_JAVA_OPTS=-Xms1g -Xmx1g",
    "xpack.monitoring.collection.enabled=true",
    "xpack.monitoring.elasticsearch.collection.enabled=true"
  ]

  networks_advanced {
    name = docker_network.elastic_net.name
  }

  mounts {
    source = docker_volume.es_data.name
    target = "/usr/share/elasticsearch/data"
    type   = "volume"
  }
}

# for kibana user creation
resource "null_resource" "create_kibana_user" {
  depends_on = [docker_container.elasticsearch]

  provisioner "local-exec" {
    command = <<EOT
curl -u elastic:${random_password.es_password.result} -X POST "http://localhost:9200/_security/user/kibana_user" \
  -H "Content-Type: application/json" \
  -d '{
    "password": "kibana_pass",
    "roles": ["kibana_system"]
  }'
EOT
  }
}

############################
# 3. Kibana
############################
resource "docker_image" "kibana" {
  name = "docker.elastic.co/kibana/kibana:8.19.0"
}

resource "docker_container" "kibana" {
  depends_on = [
    null_resource.check_docker,
    docker_container.elasticsearch
  ]

  name  = "kibana"
  image = docker_image.kibana.image_id

  ports {
    internal = 5601
    external = 5601
  }

  env = [
    "ELASTICSEARCH_HOSTS=http://elasticsearch:9200",
    "ELASTICSEARCH_USERNAME=kibana_user",
    "ELASTICSEARCH_PASSWORD=kibana_pass",
    "SERVER_NAME=kibana-local",
    "XPACK_ENCRYPTEDSAVEDOBJECTS_ENCRYPTIONKEY=something_very_long_and_random_1234567890!",
    "XPACK_SECURITY_ENCRYPTIONKEY=another_long_random_key_0987654321!",
    "XPACK_REPORTING_ENCRYPTIONKEY=third_long_random_key_ABCDEF123456!"
  ]

  networks_advanced {
    name = docker_network.elastic_net.name
  }

  mounts {
    source = docker_volume.kibana_data.name
    target = "/usr/share/kibana/data"
    type   = "volume"
  }
}

resource "docker_image" "metricbeat" {
  name = "docker.elastic.co/beats/metricbeat:8.0.0"
}

resource "docker_container" "metricbeat" {
  depends_on = [docker_container.elasticsearch]

  name  = "metricbeat"
  image = docker_image.metricbeat.image_id
  networks_advanced {
    name = docker_network.elastic_net.name
  }

  volumes {
    host_path      = "/proc"
    container_path = "/hostfs/proc"
    read_only      = true
  }

  volumes {
    host_path      = "/sys/fs/cgroup"
    container_path = "/hostfs/sys/fs/cgroup"
    read_only      = true
  }

  env = [
    "ELASTICSEARCH_HOSTS=http://elasticsearch:9200",
    "ELASTICSEARCH_USERNAME=elastic",
    "ELASTICSEARCH_PASSWORD=${random_password.es_password.result}",
    "METRICBEAT_MODULES=system",
    "METRICBEAT_PERIOD=10s",
    "METRICBEAT_SYSTEM_CPU_ENABLED=true",
    "METRICBEAT_SYSTEM_MEMORY_ENABLED=true"
  ]
}

################ Index Template ################

resource "elasticstack_elasticsearch_index_template" "acme_logs_template" {
  depends_on = [elasticstack_elasticsearch_index_lifecycle.acme_logs_retention]
  name = "logs-acme-template"
  index_patterns = ["logs-acme-*"]

  template {
    settings = jsonencode({
      "index.lifecycle.name"       = elasticstack_elasticsearch_index_lifecycle.acme_logs_retention.name
      "index.lifecycle.rollover_alias" = "logs-acme-alias"
    })

    mappings = jsonencode({
      properties = {
        "@timestamp"     = { type = "date" }
        "level"          = { type = "keyword" }
        "service"        = { type = "keyword" }
        "message"        = { type = "text" }
        "correlation_id" = { type = "keyword" }
      }
    })
  }
}

resource "elasticstack_elasticsearch_index_template" "acme_template" {
  depends_on = [elasticstack_elasticsearch_index_lifecycle.acme_logs_retention]
  name = "acme-template"
  index_patterns = ["acme-*"]

  template {
    settings = jsonencode({
      "index.lifecycle.name"       = elasticstack_elasticsearch_index_lifecycle.acme_logs_retention.name
      "index.lifecycle.rollover_alias" = "acme-alias"
    })

    mappings = jsonencode({
      properties = {
        "@timestamp"     = { type = "date" }
        "level"          = { type = "keyword" }
        "service"        = { type = "keyword" }
        "message"        = { type = "text" }
        "correlation_id" = { type = "keyword" }
      }
    })
  }
}

