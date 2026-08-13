Follow the instructions in the repository root `AGENTS.md`.

Key points: this repository is proprietary (Copyright (c) 2026 Gareth Lee
Douglas Kirman, all rights reserved, no reuse); install with
`python3 -m pip install -r requirements.txt` on Python 3.9–3.11; run tests
with `python3 -m unittest discover -s tests -v`; never weaken the security
invariants in `src/connection.py` (TLS verification, 401 lockout, header
isolation); the GitHub token is a run-time environment variable only; the
credentials in `config.yaml` and `secrets/` are intentional dummy test data
and must never be replaced with real values or reused.
