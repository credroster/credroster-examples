variable "credroster_url" {
  description = "Credroster's address, for example https://credroster.example.com."
  type        = string
}

variable "github_repository" {
  description = "The repository whose workflow reads the token, as owner/name, for example example-org/credroster-examples."
  type        = string
}

variable "github_ref" {
  description = "The branch the workflow must run on."
  type        = string
  default     = "refs/heads/main"
}
