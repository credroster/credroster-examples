# Buildkite example

A pipeline that reads a GitHub token from Credroster with the job's Buildkite OIDC token, using the
[Credroster plugin](https://github.com/credroster/credroster-buildkite-plugin). It is the Buildkite counterpart of the
[GitHub Actions workflow](../.github/workflows/read-github-token.yaml) and reads the same `github-read` spec as the
same `examples-ci` identity. No secret is stored in the pipeline or in Buildkite.

**Not tried on a real Buildkite agent yet.** The plugin is tested against a fake Credroster and agent only. This example
is the first run on the real thing, so expect to fix something; report what you find.

| File | What |
|---|---|
| [`pipeline.yml`](pipeline.yml) | One step with the plugin: it asks for `github-read` as `GITHUB_TOKEN` |
| [`read-token.sh`](read-token.sh) | The step's command: shows the redacted value in the log and calls the GitHub API with it |

## Set it up

1. **Credroster.** Run [`../terraform`](../terraform/README.md) with `buildkite_organization_slug` and
   `buildkite_pipeline_slug` set (both appear in the pipeline's URL, `buildkite.com/<organization>/<pipeline>`). It adds
   a Buildkite issuer and the trust policy `credroster-examples-buildkite`: tokens from `https://agent.buildkite.com`
   for that organization and pipeline, with the audience `<url>/w/<identity id>`, may read `github-read` as
   `examples-ci`. Add the GitHub token to the identity as for the GitHub example.
2. **The pipeline.** In Buildkite create a pipeline for this repository, set its first step to
   `buildkite-agent pipeline upload buildkite/pipeline.yml`, and add two environment variables (Pipeline settings →
   Environment variables):

   | Variable | Value |
   |---|---|
   | `CREDROSTER_URL` | Credroster's address, for example `https://credroster.example.com` |
   | `CREDROSTER_IDENTITY` | The identity's id: `terraform output identity` |

3. **An agent** with `buildkite-agent` 3.70.0 or later (for `redactor add`), `bash`, `curl` and `tar`, that can reach
   Credroster and `github.com`. Any agent works, self-hosted or Buildkite's hosted ones: the token proves the pipeline,
   not the machine.
4. **Run a build.**

## What to expect

- The step's log has a group **Reading 1 credential(s) from Credroster** from the plugin, then the step's command.
- The command prints `GITHUB_TOKEN=[REDACTED]`: the plugin added the value to the agent's redactor before the command
  started. If the real token appears, stop and report it.
- It then prints `Read as <the token's GitHub login>`.
- Credroster's audit log has a read of `github-read` by the workload `credroster-examples-buildkite`.

## Try what should fail

| Change | Expected |
|---|---|
| A pipeline slug other than the one in the policy | The step fails before the command runs: no trust policy matches the token |
| `credentials: [no-such-spec]` | The step fails before the command runs and names the spec |
| An agent older than 3.70.0 | The step fails rather than read a value it cannot hide |
| `url` with the wrong identity | The step fails with Credroster's reason (the audience does not match) |

The failures are what [reading credentials in CI](https://github.com/credroster/credroster/blob/main/docs/guide/tasks/ci.md#when-something-goes-wrong)
lists. The plugin's options are in its [README](https://github.com/credroster/credroster-buildkite-plugin#configuration).
