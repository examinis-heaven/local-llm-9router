$ErrorActionPreference = "Stop"

$ReleaseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = Split-Path -Parent $ReleaseDir
$OutDir = Join-Path $ReleaseDir "ai-local-portable"

Write-Host "=== Building 100% Offline Portable Release ==="
Write-Host "Source : $RootDir"
Write-Host "Target : $OutDir"

if (Test-Path $OutDir) {
    Remove-Item $OutDir -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# Copy root scripts and docs
$RootFiles = @(
    "start-api.bat",
    "start-api.ps1",
    "start-magnitude.bat",
    "start-magnitude.ps1",
    "magnitude-cli.bat",
    "models.ini",
    "setup.md",
    "README.md",
    "LICENSE"
)
foreach ($f in $RootFiles) {
    $src = Join-Path $RootDir $f
    if (Test-Path $src) {
        Copy-Item $src (Join-Path $OutDir $f) -Force
    }
}

# Copy bin, models, and magnitude portable runtime
foreach ($dir in @("bin", "models", "magnitude")) {
    $srcDir = Join-Path $RootDir $dir
    $dstDir = Join-Path $OutDir $dir
    if (Test-Path $srcDir) {
        Write-Host "Copying $dir/ ..."
        robocopy $srcDir $dstDir /E /R:2 /W:1 /NFL /NDL /NJH /NJS | Out-Null
        if ($LASTEXITCODE -ge 8) {
            throw "Robocopy failed for $dir (exit $LASTEXITCODE)"
        }
    } else {
        Write-Warning "Folder $dir not found at $srcDir, skipping."
    }
}

# Remove stale lock files inside portable magnitude state if any
$lockFile = Join-Path $OutDir "magnitude\.magnitude\state\application.lock"
if (Test-Path $lockFile) {
    Remove-Item $lockFile -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Done! Copy '$OutDir' to any Windows PC to run 100% offline."
