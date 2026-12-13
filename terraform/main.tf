# What the workflow in ../.github/workflows/read-github-token.yaml needs: a spec for the GitHub token it reads, an
# identity that holds the token, and a trust policy that lets the repository's workflow act as that identity.
#
# Terraform does not hold credential values. After `terraform apply`, open the identity in Credroster
# (People and workloads → Identities → examples-ci → Credentials) and add a classic GitHub token for the spec.

# The GitHub token: a classic personal access token with exactly the `repo` scope, which is what checking out another
# private repository needs. Credroster checks the scopes with GitHub when the token is added, and again later.
resource "credroster_spec" "github_read" {
  key         = "github-read"
  name        = "GitHub read (examples)"
  source      = "github"
  scopes      = ["repo"]
  description = "A classic GitHub token the credroster-examples workflow uses to check out another private repository."
}

# The workload the workflow acts as. Its id is part of the OIDC audience the workflow asks for.
resource "credroster_identity" "ci" {
  name = "examples-ci"
}

# The built-in GitHub Actions issuer, by name, so its URL is not written out here.
data "credroster_issuer" "github" {
  name = "GitHub Actions"
}

# The repository's workflow, on one branch, may read the GitHub token as examples-ci. GitHub Actions is a shared
# issuer, so the policy must pin the repository (or its owner).
resource "credroster_workload_trust" "from_github" {
  name     = "credroster-examples-main"
  issuer   = data.credroster_issuer.github.url
  audience = "${trimsuffix(var.credroster_url, "/")}/w/${credroster_identity.ci.id}"
  identity = credroster_identity.ci.name
  specs    = [credroster_spec.github_read.key]
  claims = {
    repository = var.github_repository
    ref        = var.github_ref
  }
  max_token_age_minutes = 10
}
