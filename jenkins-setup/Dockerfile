# Pinned Jenkins version: upgrade on purpose, never by accident
FROM jenkins/jenkins:2.580.3-lts

USER root

# Python: still needed until builds move to Docker agents (step 3)
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 python3-venv python3-pip \
 && rm -rf /var/lib/apt/lists/*

# Docker CLI only (no Docker engine): copied from the official image
COPY --from=docker:28-cli /usr/local/bin/docker /usr/local/bin/docker

USER jenkins