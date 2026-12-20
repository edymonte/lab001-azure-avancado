#!/usr/bin/env bash
# Roda o scan do repositório contra o SonarQube local (versão WSL/Linux do scan.ps1).
# Antes: crie o token em http://localhost:9000 (My Account > Security) e exporte:
#   export SONAR_TOKEN="<token>"
set -euo pipefail
PROJECT_KEY="${1:-lab001}"
: "${SONAR_TOKEN:?Defina SONAR_TOKEN antes de rodar (export SONAR_TOKEN=...)}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# --network host: no Docker do WSL o host.docker.internal não existe; assim o scanner enxerga localhost:9000.
docker run --rm --network host \
  -e SONAR_HOST_URL="http://localhost:9000" \
  -e SONAR_TOKEN="$SONAR_TOKEN" \
  -v "${ROOT}:/usr/src" \
  sonarsource/sonar-scanner-cli \
  "-Dsonar.projectKey=${PROJECT_KEY}" \
  "-Dsonar.qualitygate.wait=true"
