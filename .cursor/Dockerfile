# Base environment for Cursor Cloud Agents.
# Python 3.11 is the newest interpreter with prebuilt pygit2==1.12.1 wheels.
FROM python:3.11-slim-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash ubuntu
USER ubuntu
