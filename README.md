# Grapple

Grapple is a lightweight, Scoop-like package manager for Windows, built entirely in PowerShell. It aims to provide a simple command-line interface for installing, uninstalling, searching, and updating applications.

## Features (Planned)
- `grapple install <package>`: Install software from a manifest.
- `grapple uninstall <package>`: Remove installed software.
- `grapple search <package>`: Find available packages.
- `grapple update`: Update Grapple and its package manifests.

## Installation

To install Grapple, open PowerShell and run the following command:

```powershell
# In a real scenario, this would point to a raw file on your GitHub repo.
# For now, navigate to where you saved install-grapple.ps1 and run it.
# Example:
# Invoke-WebRequest -Uri "https://raw.githubusercontent.com/your-username/grapple/main/install-grapple.ps1" -UseBasicParsing | Invoke-Expression

# For testing, you can run the local script:
.\install-grapple.ps1
```

**Important:** After installation, you must restart your terminal (Command Prompt or PowerShell) for the `grapple` command to become available due to PATH environment variable changes.

## Usage

Once installed and your terminal restarted, you can use Grapple from any directory:

```cmd
# Install an application (e.g., assuming 'example-app' manifest exists)
grapple install example-app

# Search for applications (not yet implemented)
grapple search myapp

# Uninstall an application (not yet implemented)
grapple uninstall example-app

# Update Grapple and packages (not yet implemented)
grapple update
```

## Creating Package Manifests

Grapple uses JSON files as package manifests. These files define how to download and install an application.
Manifests should be placed in the `C:\Grapple\manifests` directory (or wherever you chose to install Grapple).

**Example Manifest (example-app.json):**

```json
{
    "Name": "example-app",
    "Version": "1.0.0",
    "Description": "An example application for Grapple.",
    "DownloadUrl": "https://example.com/downloads/example-app-1.0.0.zip",
    "InstallPath": "example-app",
    "Executable": "example-app.exe"
}
```

-   `Name`: Unique identifier for the package.
-   `Version`: Version of the package.
-   `Description`: A brief description.
-   `DownloadUrl`: The direct URL to the package archive (e.g., .zip, .exe installer).
-   `InstallPath`: The name of the subdirectory within `C:\Grapple\apps` where the package will be installed.
-   `Executable`: (Optional) The primary executable file within the installed package that Grapple should create a shim for in `C:\Grapple\bin`. If not specified, no shim will be created automatically.

## Development

Clone this repository to contribute:

```bash
git clone https://github.com/your-username/grapple.git
```

---
*This project is under active development.*
