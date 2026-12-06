$ErrorActionPreference = "Stop"

# Run the Open WebUI/Omnexa Python backend locally only.
# Remote access should be provided by a separately authenticated HTTPS tunnel.
$repoRoot = $PSScriptRoot
$backendPath = Join-Path $repoRoot "backend"

if (-not (Test-Path (Join-Path $backendPath "open_webui\main.py"))) {
    throw "Backend source not found at $backendPath"
}

$env:PYTHONPATH = $backendPath
$env:CORS_ALLOW_ORIGIN = "https://jershone.github.io"
$env:HOST = "127.0.0.1"
$env:PORT = "8080"

Write-Host "Starting Omnexa backend at http://127.0.0.1:8080"
Write-Host "Keep Ollama running locally at http://127.0.0.1:11434"
python -m uvicorn open_webui.main:app --host 127.0.0.1 --port 8080 --forwarded-allow-ips "127.0.0.1"
