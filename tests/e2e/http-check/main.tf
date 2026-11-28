# Helper for tests/e2e: fetches a URL with retries so assertions can check it.
terraform {
  required_version = ">= 1.9"

  required_providers {
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }
}

variable "url" {
  description = "URL to fetch."
  type        = string
}

data "http" "this" {
  url = var.url

  retry {
    attempts     = 30
    min_delay_ms = 10000
    max_delay_ms = 10000
  }
}

output "status_code" {
  description = "HTTP status code."
  value       = data.http.this.status_code
}
