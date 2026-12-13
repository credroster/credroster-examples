terraform {
  required_version = ">= 1.6"

  required_providers {
    credroster = {
      source  = "credroster/credroster"
      version = "~> 0.1"
    }
  }
}

# The address and an admin API key (Site settings → API keys). Leave them out here and set CREDROSTER_BASE_URL and
# CREDROSTER_API_KEY in the environment instead, so the key stays out of files.
provider "credroster" {
  base_url = var.credroster_url
}
