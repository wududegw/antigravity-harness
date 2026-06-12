# Install script for Windows
# Registers the harness skill globally in the Antigravity configuration directory

$ErrorActionPreference = "Stop"

# Define destination directories (check both common locations)
$configSkillsDir = Join-Path $HOME ".gemini\config\skills\harness"
$antigravitySkillsDir = Join-Path $HOME ".gemini\antigravity\skills\harness"

Write-Host "Installing Antigravity Harness..." -ForegroundColor Cyan

# Source files (if running locally) or download them
$localRepo = $PSScriptRoot
if ($localRepo -and (Test-Path (Join-Path $localRepo "SKILL.md"))) {
    Write-Host "Installing from local files at $localRepo..." -ForegroundColor Yellow
    
    foreach ($target in @($configSkillsDir, $antigravitySkillsDir)) {
        $parent = Split-Path $target -Parent
        if (Test-Path $parent) {
            Write-Host "Installing to $target..."
            if (Test-Path $target) { Remove-Item -Path $target -Recurse -Force }
            New-Item -ItemType Directory -Force -Path $target > $null
            Copy-Item -Path "$localRepo\*" -Destination $target -Recurse -Force -Exclude "install.ps1", "install.sh"
        }
    }
} else {
    Write-Host "Installing from GitHub (wududegw/antigravity-harness)..." -ForegroundColor Yellow
    $tempDir = Join-Path $env:TEMP "antigravity-harness-temp"
    if (Test-Path $tempDir) { Remove-Item -Path $tempDir -Recurse -Force }
    
    Write-Host "Cloning repository..."
    git clone --depth 1 https://github.com/wududegw/antigravity-harness.git $tempDir
    
    foreach ($target in @($configSkillsDir, $antigravitySkillsDir)) {
        $parent = Split-Path $target -Parent
        if (Test-Path $parent) {
            Write-Host "Installing to $target..."
            if (Test-Path $target) { Remove-Item -Path $target -Recurse -Force }
            New-Item -ItemType Directory -Force -Path $target > $null
            Copy-Item -Path "$tempDir\*" -Destination $target -Recurse -Force -Exclude "install.ps1", "install.sh"
        }
    }
    
    Remove-Item -Path $tempDir -Recurse -Force
}

Write-Host "Antigravity Harness installed successfully!" -ForegroundColor Green
Write-Host "Restart your Antigravity agent to load the new skill." -ForegroundColor Green
