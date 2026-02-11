# install-grapple.ps1
# This script installs Grapple, a Scoop-like package manager for Windows.

$GrappleRepoUrl = "https://github.com/ahoj416-cell/grapple" # Your GitHub repo
$InstallPath = "$env:USERPROFILE\Grapple" # User-specific install path
$GrappleScriptUrl = "$GrappleRepoUrl/raw/main/grapple.ps1"

Write-Host "Starting Grapple installation..."

# Create installation directory if it doesn't exist
if (-not (Test-Path $InstallPath)) {
    Write-Host "Creating installation directory: $InstallPath"
    New-Item -Path $InstallPath -ItemType Directory | Out-Null
}

# --- Download Grapple files ---
Write-Host "Downloading grapple.ps1 from $GrappleScriptUrl..."
try {
    Invoke-WebRequest -Uri $GrappleScriptUrl -OutFile (Join-Path $InstallPath "grapple.ps1") -UseBasicParsing
    Write-Host "grapple.ps1 downloaded successfully."
}
catch {
    Write-Host "Error downloading grapple.ps1: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# --- Setup bin directory and PATH ---
$BinPath = Join-Path $InstallPath "bin"
if (-not (Test-Path $BinPath)) {
    Write-Host "Creating bin directory: $BinPath"
    New-Item -Path $BinPath -ItemType Directory | Out-Null
}

# Add grapple.cmd shim to bin directory
$GrappleScriptPath = Join-Path $InstallPath "grapple.ps1"
$GrappleCmdContent = "@echo off`npowershell.exe -NoProfile -ExecutionPolicy Bypass -Command ""& '$GrappleScriptPath' %*"""
$GrappleCmdPath = Join-Path $BinPath "grapple.cmd"
Write-Host "Creating grapple.cmd shim at $GrappleCmdPath"
Set-Content -Path $GrappleCmdPath -Value $GrappleCmdContent -NoNewline

# Add Grapple's bin directory to the user's PATH
$CurrentPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($CurrentPath -notlike "*$BinPath*") {
    Write-Host "Adding $BinPath to user's PATH environment variable."
    [Environment]::SetEnvironmentVariable("Path", "$CurrentPath;$BinPath", "User")
    Write-Host "Please restart your terminal (cmd/PowerShell) for PATH changes to take effect."
} else {
    Write-Host "$BinPath is already in user's PATH."
}

Write-Host "`nGrapple installation complete!"
Write-Host "To start using Grapple, please restart your terminal and try:"
Write-Host "  grapple install <package>"
Write-Host "For example: grapple install example-app"
Write-Host "Your grapple.ps1 is installed in '$InstallPath'."