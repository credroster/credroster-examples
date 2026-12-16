# Credroster examples

Working examples for [Credroster](https://github.com/credroster/credroster), self-hosted credential governance: the
command line, Terraform, and a GitHub Actions workflow and a Buildkite pipeline that read a GitHub token with the
job's OIDC token.

| Folder | What |
|---|---|
| [`cli/`](cli/README.md) | The `credroster` command line: install it, sign in, and hand credentials to programs (`run`, a dotenv file, `env`, `inject`), on a laptop and in CI. |
| [`terraform/`](terraform/README.md) | The [Terraform provider](https://registry.terraform.io/providers/credroster/credroster): a spec for a GitHub token, an identity, and a trust policy for this repository's workflow. |
| [`buildkite/`](buildkite/README.md) | A Buildkite pipeline that reads the same GitHub token with the [Credroster plugin](https://github.com/credroster/credroster-buildkite-plugin), redacted in the log. |
| [`.github/workflows/read-github-token.yaml`](.github/workflows/read-github-token.yaml) | A workflow that reads the GitHub token from Credroster with [credroster-action](https://github.com/credroster/credroster-action), checks out another private repository with it, and calls the GitHub API. No secret is stored in this repository. |

## Try the workflow

1. **Set up Credroster** with [`terraform/`](terraform/README.md): it creates the `github-read` spec, the `examples-ci`
   identity and a trust policy for this repository's `main` branch.
2. **Add the token.** In Credroster open **People and workloads → Identities → examples-ci → Credentials** and add a
   classic GitHub token with exactly the `repo` scope for **GitHub read (examples)**. Credroster checks the scopes with
   GitHub.
3. **Set the repository variables** (Settings → Secrets and variables → Actions → **Variables**, not secrets: none of
   them is secret):

   | Variable | Value |
   |---|---|
   | `CREDROSTER_URL` | Credroster's address, for example `https://credroster.example.com` |
   | `CREDROSTER_IDENTITY` | The identity's id: `terraform output identity` |
   | `OTHER_REPOSITORY` | The private repository to check out, as `owner/name` |

4. **Run it** from the Actions tab: **Read a GitHub token from Credroster → Run workflow**, on `main`.

**Expect:** the job prints the token's GitHub login and the other repository's name, lists its files, and shows the
token only as `***`. Credroster's audit log has a read of `github-read` by `workload: credroster-examples-main`.

If the read fails, the step says why: [credroster-action](https://github.com/credroster/credroster-action#when-something-goes-wrong)
lists the messages. Pull requests from forks get no OIDC token, so the workflow only runs on demand.

## Versions

The examples follow the newest releases: Credroster 0.1, the CLI 0.1, the Terraform provider 0.1, credroster-action v0
and the Buildkite plugin v1.
Actions are pinned to a commit with the version in a comment; Dependabot is not set up here, so bump them by hand.

## License

[Apache License 2.0](LICENSE).
