# grapple.ps1
# Main Grapple application script

# --- Configuration ---
$GrappleDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ManifestsDir = Join-Path $GrappleDir "manifests"
$AppsDir = Join-Path $GrappleDir "apps"
$BinDir = Join-Path $GrappleDir "bin"
$RemoteManifestsBaseUrl = "https://raw.githubusercontent.com/ahoj416-cell/grapple/main/manifests"

# Ensure directories exist
if (-not (Test-Path $ManifestsDir)) { New-Item -Path $ManifestsDir -ItemType Directory | Out-Null }
if (-not (Test-Path $AppsDir)) { New-Item -Path $AppsDir -ItemType Directory | Out-Null }

# --- Helper Functions ---
function Write-GrappleMessage {
    param (
        [string]$Message,
        [string]$Type = "Info" # Info, Success, Warning, Error
    )
    switch ($Type) {
        "Info"    { Write-Host "Grapple: $Message" -ForegroundColor White }
        "Success" { Write-Host "Grapple: $Message" -ForegroundColor Green }
        "Warning" { Write-Host "Grapple: $Message" -ForegroundColor Yellow }
        "Error"   { Write-Host "Grapple: $Message" -ForegroundColor Red }
    }
}

function Get-PackageManifest {
    param (
        [string]$PackageName
    )
    $ManifestFile = "$PackageName.json"
    $LocalPath = Join-Path $ManifestsDir $ManifestFile
    
    # 1. Try local manifest
    if (Test-Path $LocalPath) {
        Write-GrappleMessage "Using local manifest for '$PackageName'."
        try {
            return Get-Content $LocalPath | ConvertFrom-Json
        }
        catch {
            Write-GrappleMessage "Failed to parse local manifest: $($_.Exception.Message)" "Error"
            return $null
        }
    }

    # 2. Try remote manifest
    $RemoteUrl = "$RemoteManifestsBaseUrl/$ManifestFile"
    Write-GrappleMessage "Local manifest not found. Trying to fetch from $RemoteUrl..."
    try {
        $response = Invoke-WebRequest -Uri $RemoteUrl -UseBasicParsing -ErrorAction Stop
        $manifest = $response.Content | ConvertFrom-Json
        
        # Save remote manifest locally for future use
        $response.Content | Set-Content -Path $LocalPath
        Write-GrappleMessage "Manifest downloaded and cached locally." "Success"
        return $manifest
    }
    catch {
        Write-GrappleMessage "Failed to find or download manifest for '$PackageName'." "Error"
        return $null
    }
}

# --- Core Commands ---
function Invoke-GrappleInstall {
    param (
        [string]$PackageName
    )

    Write-GrappleMessage "Attempting to install '$PackageName'..."

    $manifest = Get-PackageManifest -PackageName $PackageName
    if ($null -eq $manifest) { return }

    Write-GrappleMessage "Manifest found for '$PackageName'."

    # Basic validation of manifest
    if (-not $manifest.DownloadUrl) {
        Write-GrappleMessage "Manifest for '$PackageName' is missing 'DownloadUrl'." "Error"
        return
    }
    if (-not $manifest.InstallPath) {
        Write-GrappleMessage "Manifest for '$PackageName' is missing 'InstallPath'." "Error"
        return
    }

    $DownloadUrl = $manifest.DownloadUrl
    $PackageInstallPath = Join-Path $AppsDir $manifest.InstallPath
    $TempDownloadPath = Join-Path $env:TEMP "$PackageName-$($manifest.Version).zip" # Assuming zip for now

    # Create package install directory
    if (-not (Test-Path $PackageInstallPath)) {
        Write-GrappleMessage "Creating package installation directory: $PackageInstallPath"
        New-Item -Path $PackageInstallPath -ItemType Directory | Out-Null
    } else {
        Write-GrappleMessage "Package directory '$PackageInstallPath' already exists. Skipping creation." "Warning"
    }

    # Download the package
    Write-GrappleMessage "Downloading from $DownloadUrl to $TempDownloadPath..."
    try {
        Invoke-WebRequest -Uri $DownloadUrl -OutFile $TempDownloadPath -UseBasicParsing
        Write-GrappleMessage "Download complete."
    }
    catch {
        Write-GrappleMessage "Failed to download package from ${DownloadUrl}: $($_.Exception.Message)" "Error"
        Remove-Item $TempDownloadPath -ErrorAction SilentlyContinue
        return
    }

    # Extract/install (simplified for now - assumes zip)
    Write-GrappleMessage "Extracting package to $PackageInstallPath..."
    try {
        Expand-Archive -Path $TempDownloadPath -DestinationPath $PackageInstallPath -Force
        Write-GrappleMessage "Extraction complete."
    }
    catch {
        Write-GrappleMessage "Failed to extract package: $($_.Exception.Message)" "Error"
        Remove-Item $TempDownloadPath -ErrorAction SilentlyContinue
        return
    }
    finally {
        # Clean up temporary download
        Remove-Item $TempDownloadPath -ErrorAction SilentlyContinue
    }

    # Create shims (simplified - assume main executable is in the root of the extracted folder)
    if ($manifest.Executable) {
        $ExecutablePath = Join-Path $PackageInstallPath $manifest.Executable
        if (-not (Test-Path $ExecutablePath)) {
            # Try looking in subdirectories if not found in root
            $potentialExecutables = Get-ChildItem -Path $PackageInstallPath -Filter $manifest.Executable -Recurse | Select-Object -First 1
            if ($potentialExecutables) {
                $ExecutablePath = $potentialExecutables.FullName
                Write-GrappleMessage "Found executable at: $ExecutablePath"
            } else {
                Write-GrappleMessage "Executable '$($manifest.Executable)' not found within package." "Warning"
                $ExecutablePath = $null
            }
        }

        if ($ExecutablePath) {
            $ShimPath = Join-Path $BinDir "$($PackageName).cmd"
            $ShimContent = @"
@echo off
"$ExecutablePath" %*
"@
            Write-Host "Creating shim for '$PackageName' at $ShimPath"
            Set-Content -Path $ShimPath -Value $ShimContent
            Write-GrappleMessage "Shim created for '$PackageName'." "Success"
        }
    } else {
        Write-GrappleMessage "No 'Executable' defined in manifest for shim creation." "Warning"
    }

    Write-GrappleMessage "'$PackageName' installed successfully!" "Success"
}

function Invoke-GrappleUninstall {
    param (
        [string]$PackageName
    )
    Write-GrappleMessage "Attempting to uninstall '$PackageName'..."

    $manifest = Get-PackageManifest -PackageName $PackageName
    if ($null -eq $manifest) {
        Write-GrappleMessage "Cannot uninstall '$PackageName' because manifest was not found." "Error"
        return
    }

    # 1. Remove Shim
    $ShimPath = Join-Path $BinDir "$($PackageName).cmd"
    if (Test-Path $ShimPath) {
        Write-GrappleMessage "Removing shim: $ShimPath"
        Remove-Item $ShimPath -Force
    }

    # 2. Remove App Directory
    $PackageInstallPath = Join-Path $AppsDir $manifest.InstallPath
    if (Test-Path $PackageInstallPath) {
        Write-GrappleMessage "Removing application files from: $PackageInstallPath"
        Remove-Item $PackageInstallPath -Recurse -Force
    } else {
        Write-GrappleMessage "Application directory not found at $PackageInstallPath. It might have been already removed." "Warning"
    }

    # 3. Remove Local Manifest
    $LocalManifestPath = Join-Path $ManifestsDir "$PackageName.json"
    if (Test-Path $LocalManifestPath) {
        Write-GrappleMessage "Removing local manifest: $LocalManifestPath"
        Remove-Item $LocalManifestPath -Force
    }

    Write-GrappleMessage "'$PackageName' has been uninstalled successfully!" "Success"
}

function Invoke-GrappleSearch {
    param (
        [string]$SearchTerm
    )
    Write-GrappleMessage "Searching for '$SearchTerm' is not yet implemented." "Warning"
}

function Invoke-GrappleUpdate {
    Write-GrappleMessage "Updating Grapple and packages is not yet implemented." "Warning"
}

# --- Argument Parsing ---
if ($args.Count -eq 0) {
    Write-GrappleMessage "Usage: grapple <command> [package]" "Info"
    Write-Host "Available commands: install, uninstall, search, update"
    exit 0
}

$command = $args[0]
$package = if ($args.Count -gt 1) { $args[1] } else { $null }

switch ($command) {
    "install" {
        if (-not $package) {
            Write-GrappleMessage "Usage: grapple install <package-name>" "Error"
            exit 1
        }
        Invoke-GrappleInstall -PackageName $package
    }
    "uninstall" {
        if (-not $package) {
            Write-GrappleMessage "Usage: grapple uninstall <package-name>" "Error"
            exit 1
        }
        Invoke-GrappleUninstall -PackageName $package
    }
    "search" {
        if (-not $package) {
            Write-GrappleMessage "Usage: grapple search <search-term>" "Error"
            exit 1
        }
        Invoke-GrappleSearch -SearchTerm $package
    }
    "update" {
        Invoke-GrappleUpdate
    }
    default {
        Write-GrappleMessage "Unknown command: '$command'." "Error"
        Write-Host "Available commands: install, uninstall, search, update"
        exit 1
    }
}
