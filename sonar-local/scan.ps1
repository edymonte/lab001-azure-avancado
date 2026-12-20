# Roda o scan do repositório contra o SonarQube local.
# Antes: crie o token em http://localhost:9000 (My Account > Security) e exporte:
#   $env:SONAR_TOKEN = "<token>"
param([string]$ProjectKey = "lab001")
$ErrorActionPreference = "Stop"
if (-not $env:SONAR_TOKEN) { throw "Defina `$env:SONAR_TOKEN antes de rodar." }
$root = (Resolve-Path "$PSScriptRoot\..").Path
docker run --rm `
  -e SONAR_HOST_URL="http://host.docker.internal:9000" `
  -e SONAR_TOKEN=$env:SONAR_TOKEN `
  -v "${root}:/usr/src" `
  sonarsource/sonar-scanner-cli `
  "-Dsonar.projectKey=$ProjectKey" `
  "-Dsonar.qualitygate.wait=true"
