# Elasticsearch & Kibana Terraform Deployment

This repository contains Terraform configurations to deploy Elasticsearch, Kibana, Metricbeat, and sample dashboards using Docker containers. It also includes sample resources like ILM policies, index templates, and alerting rules.

## Prerequisites

- [Terraform >= 1.0.0](https://www.terraform.io/downloads)
- [Docker](https://www.docker.com/get-started) installed and running
- Sufficient system resources (RAM and CPU) to run Elasticsearch and Kibana

## Folder Structure

## Instructions

### 1. Initialize Terraform

terraform init

### 2. Validate , plan & apply 

terraform validate
terraform plan
terraform apply  
#
Terraform will create Docker containers for Elasticsearch, Kibana, and Metricbeat.
ILM policies, index templates, dashboards, and alerting rules will be applied.
#

### 3. Verify Containers & logs
docker logs elasticsearch
docker logs kibana
docker logs metricbeat

### 4. Access Kibana & Verify ILM,Dashboard,API,Rules

Kibana will be available at: http://localhost:5601
Default credentials (as defined in Terraform)

http://localhost:5601/app/management/data/index_lifecycle_management/policies

http://localhost:5601/app/management/insightsAndAlerting/triggersActions/rules

http://localhost:5601/app/dashboards


### 5. Access Elastic & verify 
Elastic will be available at: http://localhost:9200

http://localhost:5601/app/management/security/api_keys

### Ingest data using logstash
Run bin/logstash -f config/logstash.conf