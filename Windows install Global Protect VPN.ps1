# ==========================================
# GlobalProtect Deployment Script (Fleet)
# - Install only if not installed
# - Configure Portal: 27.107.111.86
# ==========================================

$FileID = "1aAwZ7po0T9y1Q2njzWzgtiZpQYJbQQSj"
$DownloadURL = "https://drive.google.com/uc?export=download&id=$FileID"
$TempPath = "$env:TEMP\GlobalProtect64.msi"
$PortalAddress = "27.107.111.86"

# --------------------------------------------------
# Check if GlobalProtect already installed
# --------------------------------------------------

$gpInstalled = Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* `
    | Where-Object { $_.DisplayName -like "*GlobalProtect*" }

if ($gpInstalled) {
    Write-Host "GlobalProtect already installed. Skipping installation."
}
else {
    Write-Host "Downloading GlobalProtect..."

    try {
        Invoke-WebRequest -Uri $DownloadURL -OutFile $TempPath -UseBasicParsing
    }
    catch {
        Write-Host "Download failed."
        exit 1
    }

    if (!(Test-Path $TempPath)) {
        Write-Host "MSI not found after download."
        exit 1
    }

    Write-Host "Installing GlobalProtect silently..."

    $install = Start-Process "msiexec.exe" -ArgumentList "/i `"$TempPath`" /qn /norestart" -Wait -PassThru

    if ($install.ExitCode -ne 0) {
        Write-Host "Installation failed with exit code $($install.ExitCode)"
        exit 1
    }

    Remove-Item $TempPath -Force
    Write-Host "Installation completed."
}

# --------------------------------------------------
# Configure Portal Address
# --------------------------------------------------

Write-Host "Configuring Portal..."

$registryPath = "HKLM:\SOFTWARE\Palo Alto Networks\GlobalProtect\Settings"

if (!(Test-Path $registryPath)) {
    New-Item -Path $registryPath -Force | Out-Null
}

New-ItemProperty -Path $registryPath `
    -Name "Portal" `
    -Value $PortalAddress `
    -PropertyType String `
    -Force | Out-Null

Write-Host "Portal set to $PortalAddress"

exit 0