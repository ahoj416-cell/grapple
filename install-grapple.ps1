# install-grapple.ps1
# This script installs Grapple, a Scoop-like package manager for Windows.

$GrappleRepoUrl = "https://github.com/your-username/grapple" # Placeholder for your GitHub repo
$InstallPath = "$env:ProgramFiles\Grapple" # Or "$env:USERPROFILE\Grapple" for user-specific install

Write-Host "Starting Grapple installation..."

# Create installation directory if it doesn't exist
if (-not (Test-Path $InstallPath)) {
    Write-Host "Creating installation directory: $InstallPath"
    New-Item -Path $InstallPath -ItemType Directory | Out-Null
}

# --- Download Grapple files ---
# For a real implementation, you would clone the repo or download specific files.
# For now, we'll assume the user downloads the zip and extracts it,
# or we would use Invoke-WebRequest to get the raw files.
# For simplicity in this initial setup, we're assuming this script is run within the
# grappledirectory already containing grapple.ps1, grapple.cmd etc.,
# and we're just setting up PATH and basic structure.
# A more robust script would download these from GitHub.

# Example of downloading a single file (adjust for full repo):
# Write-Host "Downloading grapple.ps1..."
# Invoke-WebRequest -Uri "$GrappleRepoUrl/raw/main/grapple.ps1" -OutFile "$InstallPath\grapple.ps1"

# --- Setup bin directory and PATH ---
$BinPath = Join-Path $InstallPath "bin"
if (-not (Test-Path $BinPath)) {
    Write-Host "Creating bin directory: $BinPath"
    New-Item -Path $BinPath -ItemType Directory | Out-Null
}

# Add grapple.cmd shim to bin directory
$GrappleCmdContent = @"
@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& ""$InstallPath\grapple.ps1"" %*""
"@
$GrappleCmdPath = Join-Path $BinPath "grapple.cmd"
Write-Host "Creating grapple.cmd shim at $GrappleCmdPath"
Set-Content -Path $GrappleCmdPath -Value $GrappleCmdContent

# Add Grapple's bin directory to the user's PATH
$CurrentPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($CurrentPath -notlike "*$BinPath*") {
    Write-Host "Adding $BinPath to user's PATH environment variable."
    [Environment]::SetEnvironmentVariable("Path", "$CurrentPath;$BinPath", "User")
    Write-Host "Please restart your terminal (cmd/PowerShell) for PATH changes to take effect."
} else {
    Write-Host "$BinPath is already in user's PATH."
}

# --- Create manifests and apps directories (if not handled by repo download) ---
$ManifestsPath = Join-Path $InstallPath "manifests"
if (-not (Test-Path $ManifestsPath)) {
    Write-Host "Creating manifests directory: $ManifestsPath"
    New-Item -Path $ManifestsPath -ItemType Directory | Out-Null
}

$AppsPath = Join-Path $InstallPath "apps"
if (-not (Test-Path $AppsPath)) {
    Write-Host "Creating apps directory: $AppsPath"
    New-Item -Path $AppsPath -ItemType Directory | Out-Null
}

Write-Host "`nGrapple installation complete!"
Write-Host "To start using Grapple, please restart your terminal and try:"
Write-Host "  grapple install <package>"
Write-Host "For example: grapple install example-app"
Write-Host "Remember to put your grapple.ps1 in '$InstallPath' and your manifest files in '$ManifestsPath'."
Write-Host "Also, ensure the main grapple.ps1 script is present in '$InstallPath'."
