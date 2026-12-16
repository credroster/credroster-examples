# The optional Buildkite example (../buildkite): it reads the same GitHub token as the GitHub Actions workflow, as the
# same identity. Set buildkite_organization_slug and buildkite_pipeline_slug to create it; with the pipeline slug empty
# nothing here is created.
#
# Buildkite is not a built-in issuer, so it is added as a generic one. Its tokens come from one address shared by every
# Buildkite customer, so the policy pins both slugs: the organization alone would let any of its pipelines in, and the
# pipeline slug alone would match another organization's pipeline of the same name.
locals {
  buildkite = var.buildkite_pipeline_slug != "" ? 1 : 0
}

resource "credroster_issuer" "buildkite" {
  count   = local.buildkite
  name    = "Buildkite"
  family  = "generic"
  address = "https://agent.buildkite.com"
}

resource "credroster_workload_trust" "from_buildkite" {
  count    = local.buildkite
  name     = "credroster-examples-buildkite"
  issuer   = credroster_issuer.buildkite[0].url
  audience = "${trimsuffix(var.credroster_url, "/")}/w/${credroster_identity.ci.id}"
  identity = credroster_identity.ci.name
  specs    = [credroster_spec.github_read.key]
  claims = {
    organization_slug = var.buildkite_organization_slug
    pipeline_slug     = var.buildkite_pipeline_slug
  }
  max_token_age_minutes = 10

  lifecycle {
    precondition {
      condition     = var.buildkite_organization_slug != ""
      error_message = "Set buildkite_organization_slug too: the trust policy pins the organization and the pipeline."
    }
  }
}
