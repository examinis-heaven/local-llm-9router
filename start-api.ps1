$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ServerExe = Join-Path $RootDir "bin\llama-server.exe"
$PresetFile = Join-Path $RootDir "models.ini"

if (-not (Test-Path $ServerExe)) {
    throw "llama-server.exe not found at $ServerExe"
}
if (-not (Test-Path $PresetFile)) {
    throw "Preset file not found at $PresetFile"
}

Write-Host "Starting Multi-Model OpenAI-compatible API on http://127.0.0.1:8080/v1 ..."
Write-Host "Using preset: $PresetFile (auto-swap max 1 model in VRAM)"

Get-Process -Name "llama-server" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

& $ServerExe `
    --models-preset $PresetFile `
    --models-max 1 `
    --host 127.0.0.1 `
    --port 8080
