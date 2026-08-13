# GitGoat — Private Secure Build

**Copyright (c) 2026 Gareth Lee Douglas Kirman. All rights reserved.**

This repository is proprietary. **No reuse is permitted**: no person or
entity may use, copy, modify, distribute, or otherwise exploit any part of
this repository — including its data, branding, or content, and including in
any secondary account — without prior express written consent. See
[LICENSE](LICENSE) for the full terms.

Portions are derived from Arnica's GitGoat under the MIT License; the
original notice is preserved in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

# About GitGoat for GitHub

GitGoat enables DevOps and Engineering teams to test security products
intending to integrate with GitHub. GitGoat is a learning and training
project that demonstrates common configuration errors that can potentially
allow adversaries to introduce code to production.

![logo](images/gitgoat-logo.png)

## Security hardening in this build

This build locks down credential handling end to end:

* TLS certificate verification is enforced on every GitHub API request.
* HTTP 401 responses are treated as expired/revoked/invalid tokens: they are
  never retried, and the failing token is **locked out from any reuse** for
  the remainder of the run.
* Authorization headers are isolated per client and per request, so one
  account's token can never leak into another account's requests.
* The GitHub token can only be supplied at run time as an environment
  variable. It is never accepted as a Docker build argument and can never be
  baked into image layers.
* The Docker image is a hardened multi-stage build: dependencies are
  installed from prebuilt wheels, the container runs as a non-root user, and
  Compose runs with `no-new-privileges` and all capabilities dropped.

## Important note
> Since GitGoat creates misconfigured assets on GitHub, it is warmly
> recommended to avoid using it in a production organization.

## Prerequisites
Here is what you need before kicking off the process:
* Python3 or Docker
* Account on GitHub

# Getting started

## Create organization
At this point, GitHub does not support the creation of an organization via
APIs. Thus, the organization needs to be created via the user interface.
Below are the steps to create an organization:
1. Login to GitHub and navigate to the [organization creation page](https://github.com/account/organizations/new?plan=team_free).
2. Fill the `Organization account name` (e.g. GitGoat-Demo), "Contact email",
   and select `My personal account` under the "This organization belongs to"
   section. Click on next and skip the next screen of adding organization
   members.

## Create a Personal Access Token (PAT) to GitHub
A PAT is required to run GitGoat in order to create repositories and teams,
and invite members to the organization created in the previous step.
To create a PAT, follow these steps:
1. Go to the [new tokens page](https://github.com/settings/tokens/new "GitHub New Tokens Page"). If you are redirected to the login page, authenticate yourself.
2. Fill the fields in the "New personal access token page" and then click on `Generate token`:
   * Set the `expiration` time as needed. Since it will be used only to execute GitGoat, a short expiration time is preferred.
   * Select the following scopes: `repo`, `workflow`, `admin:org`, and `delete_repo`.
3. Make sure to copy your personal access token now. It will be required for the next step.

> [!CAUTION]
> Supply the token only as a run-time environment variable. Never commit it,
> never pass it as a Docker build argument, and never paste it into files in
> this repository. Tokens that fail authentication are locked out from reuse
> for the remainder of the run.

## Run with Docker Compose
Build and run the hardened container. The token is read from your host
environment and injected at run time:
```bash
export github_token=[YOUR_PAT]
docker compose run --rm gitgoat python3 run.py --org [YOUR_ORGANIZATION_NAME]
```

## Run a Docker container directly
Build the image locally:
```bash
docker build -t gitgoat:local .
```
Run the container by injecting the PAT as an environment variable:
```bash
docker run -ti --env github_token=[YOUR_PAT] --rm gitgoat:local python3 run.py --org [YOUR_ORGANIZATION_NAME]
```

### Additional configurations
> GitGoat can be customized in the `config.yaml` file. To modify this file or
> run GitGoat with multiple variations of the config file, please follow the
> instructions below.

## Run Locally
### Set the environment variable
Open your preferred terminal, clone this repo and change the directory to the
GitGoat folder. On Mac/Linux, set the environment variable `github_token`
using the following command:
```bash
export github_token=[YOUR_PAT]
```
On Windows, use the following command:
```bash
set github_token=[YOUR_PAT]
```

### Install the requirements
Install the required libraries to run GitGoat with the following command:
```bash
python3 -m pip install -r requirements.txt
```

### Run GitGoat
This is the moment of truth, go for it!
```bash
python3 run.py --org [YOUR_ORGANIZATION_NAME]
```
The configuration file `config.yaml` can be adjusted as needed, or if
multiple files are used, add `--config [YOUR_CONFIG_FILE.yaml]` to the
execution path above. The member accounts in this file are dummy accounts
that exist only to create commits in your organization; their credentials are
invalid placeholders and must not be reused anywhere.

## Validate the results
If everything went well, you should see the following in your newly created organization:
* 5 new repositories named Echinacea, Lavender, Chamomile, Calendula, Tarragon (we like the herbs theme).
* Many teams with the naming convention [repository_name]-[admin/maintain/triage/push/pull]. Each team has a specific permission to the associated repository.
* 5 users named miker-gg (a.k.a. Mike Roservice), archie-gg (a.k.a. Archie Tekkt), billdp-gg (a.k.a. Bill De Pipeline), codeyf-gg (a.k.a. Codey Fie) and debu-gg (a.k.a. Deb Ugeen) as members in the organization and the teams.
* Many commits by the users in the last 12 months. Keep in mind that the commit dates vary, but there is only a single push by every user to the relevant repository.

# How to use GitGoat

## Avoid changing the built-in repositories visibility
GitGoat generates **valid** and invalid secrets to test hardcoded secrets
detectors. **Please keep the repositories private** in order to avoid a
situation where GitHub blocks the valid secrets when they are exposed
publicly.

# AI coding environments

This repository is configured to run in every major AI coding environment.
[`AGENTS.md`](AGENTS.md) is the canonical instruction file; every other
entry point defers to it, including the proprietary no-reuse terms and the
security invariants agents must not undo.

| Platform | Configuration |
| --- | --- |
| Cursor (Cloud Agents) | `.cursor/environment.json` + `.cursor/Dockerfile` |
| OpenAI Codex and other `AGENTS.md`-aware agents | `AGENTS.md` |
| Claude Code | `CLAUDE.md` |
| GitHub Copilot (chat and code review) | `.github/copilot-instructions.md` |
| GitHub Copilot coding agent | `.github/workflows/copilot-setup-steps.yml` |
| Gemini CLI | `GEMINI.md` |
| GitHub Codespaces / Dev Containers (VS Code, JetBrains) | `.devcontainer/devcontainer.json` |

# Publishing across coding platforms

* **Container image:** every push to `main` builds and publishes the Docker
  image to GitHub Container Registry (`.github/workflows/docker-image.yml`).
* **Repository mirrors:** `.github/workflows/mirror.yml` pushes `main` to
  GitLab, Bitbucket, Codeberg, and Azure DevOps. Each mirror activates when
  its repository Actions secret (`GITLAB_MIRROR_URL`, `BITBUCKET_MIRROR_URL`,
  `CODEBERG_MIRROR_URL`, `AZURE_DEVOPS_MIRROR_URL`) is set to a push URL with
  an embedded access token; unconfigured mirrors are skipped. Create each
  mirror repository as **private** and empty before enabling its secret.

The license travels with every mirror and image: all copies remain
proprietary, all rights reserved, no reuse permitted.

# Reporting issues
This is a private, proprietary build. See [SECURITY.md](SECURITY.md) for how
to report vulnerabilities. External contributions are not accepted.
