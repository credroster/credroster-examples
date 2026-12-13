# CLI examples

The `credroster` command line reads credentials from Credroster and hands them to the programs that need them. It needs no
admin rights and manages nothing. The full guide is
[reading credentials from a terminal or a pipeline](https://github.com/credroster/credroster/blob/main/docs/guide/tasks/cli.md).

The examples use the spec keys `github-read` (the GitHub token from [`../terraform`](../terraform/README.md)),
`deploy-key` and `registry-read`. Use your own.

| File | What |
|---|---|
| [`install.sh`](install.sh) | Installs the newest release into `~/.local/bin`, after checking it against `SHA256SUMS` and, with a signed-in GitHub CLI, its build attestation |
| [`app.env`](app.env) | A dotenv file for `credroster run --config`: which credentials a program gets, safe to commit |
| [`config.yaml.tmpl`](config.yaml.tmpl) | A template for `credroster inject` |
| [`deploy.sh`](deploy.sh) | A script that expects its credentials from `credroster run` |

## Install

```bash
./install.sh
```

Or by hand, with the same checks:

```bash
base=https://github.com/credroster/credroster-cli/releases/latest/download
curl -fsSLO "$base/credroster_linux_amd64.tar.gz" -O "$base/SHA256SUMS"
sha256sum --ignore-missing -c SHA256SUMS
gh attestation verify credroster_linux_amd64.tar.gz -R credroster/credroster-cli
tar -xzf credroster_linux_amd64.tar.gz && install credroster_linux_amd64/credroster ~/.local/bin/
```

## Sign in

On your laptop, sign in with the browser. The session reads every credential you hold, for 12 hours by default:

```bash
credroster login --url https://credroster.example.com
credroster ls                     # what you can read, and whether each is available
```

For a script, a cron job or an agent, create an exchange token in the web app (**Tokens → Create a token**), limited to
the specs it needs, and pass it in the environment:

```bash
export CREDROSTER_URL=https://credroster.example.com
export CREDROSTER_TOKEN=cst_...    # or: op read op://Private/credroster/token | credroster login --with-token
```

## Hand credentials to a program

**`run`** is the one to prefer: it sets the variables and replaces itself with the program, and prints nothing.

```bash
credroster run github-read=GH_TOKEN deploy-key -- ./deploy.sh staging
```

`deploy.sh` sees `GH_TOKEN` and `DEPLOY_KEY`. If any read fails, it does not start.

**A dotenv file** keeps the mapping next to the program. [`app.env`](app.env) mixes credentials
(`credroster://<spec-key>`) with plain settings:

```bash
credroster run --config app.env -- ./serve
```

**`env`** prints values for `eval`, or writes a file readable only by you:

```bash
eval "$(credroster env github-read=GH_TOKEN)"
credroster env --config app.env --format dotenv --out .env.local
```

**`inject`** fills a configuration file from a template:

```bash
credroster inject -i config.yaml.tmpl -o config.yaml
```

**`get`** prints one value, for a single command:

```bash
curl -H "Authorization: Bearer $(credroster get deploy-key)" https://api.example.com/deploy
```

`env`, `inject` and `get` put values in your shell, a file or a command line; `run` keeps them in the program's
environment only.

## In CI, with the job's own token

A CI job reads as an identity, with the OIDC token its platform gives it; nothing is stored. With the identity and
trust policy from [`../terraform`](../terraform/README.md), in a GitHub Actions job:

```yaml
permissions:
  id-token: write
steps:
  - env:
      CREDROSTER_URL: ${{ vars.CREDROSTER_URL }}
      CREDROSTER_IDENTITY: ${{ vars.CREDROSTER_IDENTITY }}
    run: credroster env --oidc github github-read=GH_TOKEN --format github-env
  - run: gh api user --jq .login     # sees GH_TOKEN, masked in the log
```

[credroster-action](https://github.com/credroster/credroster-action) installs nothing and does the same in one step;
[the workflow in this repository](../.github/workflows/read-github-token.yaml) uses it. On GitLab and Buildkite:

```yaml
# GitLab CI
deploy:
  id_tokens:
    CREDROSTER_ID_TOKEN:
      aud: https://credroster.example.com/w/<identity id>
  script:
    - credroster run --url https://credroster.example.com --oidc gitlab deploy-key -- ./deploy.sh
```

```bash
# Buildkite step
credroster run --url https://credroster.example.com --oidc buildkite --identity <identity id> deploy-key -- ./deploy.sh
```
