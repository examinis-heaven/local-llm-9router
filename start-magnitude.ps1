$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$MagRoot = Join-Path $RootDir "magnitude"
$MagExe = Join-Path $MagRoot "magnitude.exe"
$ModelsDir = Join-Path $RootDir "models"
$ConfigFile = Join-Path $MagRoot ".magnitude\config.json"

if (-not (Test-Path $MagExe)) {
    throw "Portable magnitude.exe not found at $MagExe"
}

# Point HOME / USERPROFILE to portable folder so all config, cache, and runtime stay self-contained
$env:USERPROFILE = $MagRoot
$env:HOME = $MagRoot

# Ensure explicit private ownership ACL on .magnitude and .magnitude\state
$MagDataDir = Join-Path $MagRoot ".magnitude"
$MagStateDir = Join-Path $MagDataDir "state"
$me = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
foreach ($dir in @($MagDataDir, $MagStateDir)) {
    if (Test-Path $dir) {
        $aclOut = icacls $dir
        if ($aclOut -match "Authenticated Users|BUILTIN\\Users|\(I\)") {
            icacls $dir /inheritance:r /grant:r "${me}:(OI)(CI)F" "SYSTEM:(OI)(CI)F" "Administrators:(OI)(CI)F" /Q | Out-Null
        }
    }
}

# Ensure models folder path in config.json matches current portable location
if (Test-Path $ConfigFile) {
    $cfg = Get-Content $ConfigFile -Raw | ConvertFrom-Json
    if (-not $cfg.models) { $cfg | Add-Member -MemberType NoteProperty -Name "models" -Value @{} }
    $cfg.models.paths = @($ModelsDir)
    $cfg | ConvertTo-Json -Depth 10 | Set-Content $ConfigFile -Encoding UTF8
}

Write-Host "Starting Portable Magnitude Server..."
Write-Host "Portable Home : $MagRoot"
Write-Host "Models Folder : $ModelsDir"
Write-Host "OpenAI API    : http://127.0.0.1:10100/inference/v1"
Write-Host "Web UI        : http://127.0.0.1:10100"

& $MagExe serve
