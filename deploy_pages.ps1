# Deploys site/ (made by `python -X utf8 -m pchunt.export_site`) to Cloudflare Pages: https://pc-hunt-egypt.pages.dev
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File egypt_pc_stores\deploy_pages.ps1
# Not from Python: the Microsoft Store Python redirects AppData for its child processes, so wrangler started from it
# cannot see its own login. Pages limit: 25 MiB per file (export_site keeps offers files ~13 MB).
$ErrorActionPreference = 'Stop'
$site = Join-Path $PSScriptRoot 'site'
if (-not (Test-Path (Join-Path $site 'data\meta.json'))) { throw "no export in $site" }
# run outside the repo so wrangler does not read this folder's git state
$tmp = Join-Path ([IO.Path]::GetTempPath()) 'pchunt-deploy'
New-Item -ItemType Directory -Force $tmp | Out-Null
Push-Location $tmp
try {
  & npx --yes wrangler@4 pages deploy $site --project-name pc-hunt-egypt --branch main --commit-dirty=true
  if ($LASTEXITCODE -ne 0) { throw "wrangler exited with $LASTEXITCODE" }
} finally { Pop-Location }
