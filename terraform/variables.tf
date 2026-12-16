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

variable "buildkite_organization_slug" {
  description = "Your Buildkite organization's slug, for the optional Buildkite example (buildkite/). Leave it and the pipeline slug empty to skip it."
  type        = string
  default     = ""
}

variable "buildkite_pipeline_slug" {
  description = "The Buildkite pipeline's slug, for the optional Buildkite example. Leave it empty to skip the example."
  type        = string
  default     = ""
}
