# Bootstrap ÚNICO (rodar local, logado com `az login` e `gh auth login`).
# Cria: RG + Storage do state, App Registration com credenciais federadas (OIDC),
# roles, e grava as variáveis no repositório GitHub. Sem secrets.
param(
  [Parameter(Mandatory)][string]$Repo,            # ex: edymonte/lab001-azure
  [string]$Location = "eastus2",
  [string]$StateRg  = "rg-tfstate-001",
  [string]$StateSa  = "sttfstatelab001$((Get-Random -Maximum 9999).ToString('0000'))",
  [string]$AppName  = "sp-gh-lab001"
)
$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true   # aborta se az/gh retornar erro
$Tags   = @("Owner=edymonte","Environment=prd","CostCenter=lab")
$sub    = az account show --query id -o tsv
$tenant = az account show --query tenantId -o tsv

az group create -n $StateRg -l $Location --tags $Tags -o none
az storage account create -n $StateSa -g $StateRg -l $Location --sku Standard_LRS `
  --min-tls-version TLS1_2 --allow-blob-public-access false --allow-shared-key-access false --tags $Tags -o none
az storage container create -n tfstate --account-name $StateSa --auth-mode login -o none

$clientId = az ad app create --display-name $AppName --query appId -o tsv
az ad sp create --id $clientId -o none

# Credenciais federadas: main (apply), pull_request (plan), environment prd (aprovação)
# GitHub emite o subject OIDC com IDs imutáveis: repo:<owner>@<id>/<repo>@<id>
$ids    = gh api "repos/$Repo" --jq '[.owner.login,.owner.id,.name,.id] | @tsv'
$o,$oid,$n,$rid = $ids -split "`t"
$Pfx    = "repo:$o@$oid/$n@$rid"
$subjects = @{
  "gh-main" = "${Pfx}:ref:refs/heads/main"
  "gh-pr"   = "${Pfx}:pull_request"
  "gh-env-hml" = "${Pfx}:environment:hml"
  "gh-env-prd" = "${Pfx}:environment:prd"
}
foreach ($k in $subjects.Keys) {
  $body = @{ name=$k; issuer="https://token.actions.githubusercontent.com"
             subject=$subjects[$k]; audiences=@("api://AzureADTokenExchange") } | ConvertTo-Json -Compress
  $f = New-TemporaryFile; Set-Content $f $body
  az ad app federated-credential create --id $clientId --parameters "@$f" -o none
  Remove-Item $f
}

# Roles: Contributor na assinatura (lab) + dados do blob para o state
$scope = "/subscriptions/$sub"
az role assignment create --assignee $clientId --role Contributor --scope $scope -o none
$saId = az storage account show -n $StateSa -g $StateRg --query id -o tsv
az role assignment create --assignee $clientId --role "Storage Blob Data Contributor" --scope $saId -o none

# Variáveis do repo (não são secrets)
gh variable set AZURE_CLIENT_ID       -b $clientId -R $Repo
gh variable set AZURE_TENANT_ID       -b $tenant   -R $Repo
gh variable set AZURE_SUBSCRIPTION_ID -b $sub      -R $Repo
gh variable set TFSTATE_RG            -b $StateRg  -R $Repo
gh variable set TFSTATE_SA            -b $StateSa  -R $Repo

if (-not $clientId) { throw "client id vazio" }
Write-Host "OK. Crie o environment 'prd' (com required reviewers) em Settings > Environments."
