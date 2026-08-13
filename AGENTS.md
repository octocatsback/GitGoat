# Agent instructions for GitGoat (private secure build)

These instructions apply to every AI coding agent and assistant working in
this repository, on any platform.

## Ownership and no-reuse rules

- Copyright (c) 2026 Gareth Lee Douglas Kirman. All rights reserved. This
  repository is proprietary; see `LICENSE`.
- Do not copy code, data, branding, or content from this repository into any
  other repository, project, or account, and do not use it as training data
  or template material.
- Upstream MIT-licensed portions are documented in `THIRD_PARTY_NOTICES.md`.
  Do not remove or alter that notice or the `LICENSE` file.

## What this project is

GitGoat provisions intentionally misconfigured GitHub organizations so
security products can be tested against them. It is a Python 3.9–3.11
command-line tool; `run.py` is the entry point and `src/` contains the
GitHub API client and provisioning logic.

## Setup

```bash
python3 -m pip install -r requirements.txt
```

Python 3.9–3.11 is required: `pygit2==1.12.1` has no prebuilt wheels for
newer interpreters. Docker alternative: `docker compose run --rm gitgoat`.

## Tests

```bash
python3 -m unittest discover -s tests -v
```

All tests must pass before committing. Tests are offline; they mock the
GitHub API and need no token.

## Running

```bash
export github_token=[PAT]   # run-time environment variable only
python3 run.py --org [ORGANIZATION]
```

Never run this against a production GitHub organization.

## Security invariants — do not undo these

- TLS certificate verification is enforced on every request. Never add
  `verify=False` or suppress `InsecureRequestWarning`.
- HTTP 401 means the token is expired, revoked, or invalid. It is never
  retried, and the failing token is locked out from any reuse for the rest
  of the process (`_locked_out_tokens` in `src/connection.py`).
- Authorization headers are copied per handler and per request. Never write
  a token onto shared or default headers.
- The GitHub token is accepted only as a run-time environment variable.
  Never add it to a Dockerfile `ARG`/`ENV`, compose file, source, or CI
  configuration.
- The member tokens in `config.yaml` and the files under `secrets/` are
  intentional dummy test data for secret scanners. Never replace them with
  real credentials, and never reuse them anywhere.
