terraform {
  required_version = ">= 1.6"
  required_providers {
    google = { source = "hashicorp/google", version = "~> 6.0" }
  }
}

variable "project_id" {
  type = string
}

variable "picker_origin" {
  type    = string
  default = "http://localhost:8794"
}

provider "google" {
  project               = var.project_id
  billing_project       = var.project_id
  user_project_override = true
}

data "google_project" "this" {}

# Drive API ja Drive MCP API connectorille, Picker API sivulle, API Keys API avaimen luontiin.
resource "google_project_service" "apis" {
  for_each           = toset(["drive.googleapis.com", "drivemcp.googleapis.com", "picker.googleapis.com", "apikeys.googleapis.com"])
  service            = each.value
  disable_on_destroy = false
}

resource "google_apikeys_key" "picker" {
  name         = "drive-picker"
  display_name = "Drive Picker (localhost)"
  restrictions {
    api_targets {
      service = "picker.googleapis.com"
    }
    browser_key_restrictions {
      allowed_referrers = ["${var.picker_origin}/*"]
    }
  }
  depends_on = [google_project_service.apis]
}

output "project_number" {
  value = data.google_project.this.number
}

output "api_key" {
  value     = google_apikeys_key.picker.key_string
  sensitive = true
}
