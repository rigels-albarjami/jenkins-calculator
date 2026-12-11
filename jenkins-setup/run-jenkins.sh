#!/usr/bin/env bash
# Recreates the Jenkins container. Data survives in the jenkins_home volume.
set -euo pipefail

docker rm -f jenkins 2>/dev/null || true
docker run -d --name jenkins \
  -p 8081:8080 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --group-add 0 \
  --restart unless-stopped \
  my-jenkins
