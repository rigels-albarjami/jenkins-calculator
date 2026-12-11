# Pinned Jenkins version: upgrade on purpose, never by accident
FROM jenkins/jenkins:2.580.3-lts

USER root

# Docker CLI only (no Docker engine): copied from the official image
COPY --from=docker:28-cli /usr/local/bin/docker /usr/local/bin/docker

USER jenkins