output "identity" {
  description = "The identity's id: the CREDROSTER_IDENTITY repository variable for the workflow."
  value       = credroster_identity.ci.id
}

output "audience" {
  description = "The audience the workflow asks GitHub for."
  value       = credroster_workload_trust.from_github.audience
}

output "spec" {
  description = "The spec key the workflow reads."
  value       = credroster_spec.github_read.key
}
