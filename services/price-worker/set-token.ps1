# Asks for the Travelpayouts API token and stores it as a Worker secret.
# The token is typed here only: it is not shown, logged or written to disk.
$env:XDG_CONFIG_HOME = Join-Path $env:USERPROFILE '.air-monitor-cloud'
$env:WRANGLER_HIDE_BANNER = 'true'
Set-Location $PSScriptRoot
npx --no-install wrangler secret put TRAVELPAYOUTS_TOKEN
