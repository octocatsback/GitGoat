# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Builder stage: compile/collect all Python dependencies as wheels so the
# runtime image needs no build toolchain.
# ---------------------------------------------------------------------------
FROM python:3.9-slim-bookworm AS builder

COPY requirements.txt .
RUN python3 -m pip wheel --no-cache-dir --wheel-dir /wheels -r requirements.txt

# ---------------------------------------------------------------------------
# Runtime stage
#
# The GitHub token must be provided at run time (e.g. `docker run --env
# github_token=...`). Never pass it as a build arg or bake it into the image:
# build args and ENV defaults persist in the image history and leak the
# credential.
# ---------------------------------------------------------------------------
FROM python:3.9-slim-bookworm

LABEL org.opencontainers.image.title="GitGoat (private build)" \
      org.opencontainers.image.authors="Gareth Lee Douglas Kirman" \
      org.opencontainers.image.licenses="LicenseRef-Proprietary" \
      org.opencontainers.image.description="Private, proprietary build of GitGoat. All rights reserved; no reuse permitted. Derived from Arnica's GitGoat (MIT, see THIRD_PARTY_NOTICES.md)."

# Git client is required by GitGoat to clone and amend repositories.
RUN apt-get -y update \
    && apt-get -y install --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# Install dependencies from the prebuilt wheels only (no network access).
COPY --from=builder /wheels /wheels
COPY requirements.txt /tmp/requirements.txt
RUN python3 -m pip install --no-cache-dir --no-index --find-links=/wheels -r /tmp/requirements.txt \
    && rm -rf /wheels /tmp/requirements.txt

WORKDIR /app
COPY . /app

# Non-root user with an explicit UID; owns /app so GitGoat can create its
# local_repos/ and public_repos/ working directories at run time.
RUN adduser -u 5678 --disabled-password --gecos "" appuser && chown -R appuser /app
USER appuser

# Defaults only; override per run with --env config_file=... / org_names=...
ARG config_file="config.yaml"
ARG org_names=""
ENV config_file=${config_file} \
    org_names=${org_names}

CMD python3 run.py --config ${config_file} --org ${org_names}
