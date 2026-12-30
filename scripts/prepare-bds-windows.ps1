$ErrorActionPreference = "Stop"
$Version = "1.26.70.3"
$Url = "https://www.minecraft.net/bedrockdedicatedserver/bin-win/bedrock-server-$Version.zip"
$Root = Join-Path $PSScriptRoot "bds-$Version"
$Zip = Join-Path $PSScriptRoot "bds-$Version.zip"

Write-Host ""
Write-Host "Dragon Mom - optional Bedrock Dedicated Server setup"
Write-Host "Version: $Version"
Write-Host "This downloads and extracts the official server only."
Write-Host "It does NOT start the server or modify your phone world."
Write-Host ""

if (Test-Path $Root) {
  Write-Host "[STOP] $Root already exists. Rename or back it up before running again."
  exit 1
}

try {
  Write-Host "Downloading from the official Minecraft domain..."
  Invoke-WebRequest -Uri $Url -OutFile $Zip -UseBasicParsing

  if (-not (Test-Path $Zip) -or (Get-Item $Zip).Length -lt 1MB) {
    throw "The downloaded archive is missing or unexpectedly small."
  }

  Write-Host "Extracting archive..."
  Expand-Archive -LiteralPath $Zip -DestinationPath $Root

  $ServerExe = Join-Path $Root "bedrock_server.exe"
  if (-not (Test-Path $ServerExe)) {
    throw "bedrock_server.exe was not found in the extracted archive."
  }

  Write-Host ""
  Write-Host "[OK] Server files extracted to:"
  Write-Host $Root
  Write-Host ""
  Write-Host "NEXT: Read the included EULA. Only if you agree, edit eula.txt"
  Write-Host "and change eula=false to eula=true. Then start bedrock_server.exe."
  Write-Host "Do not copy or move your only phone world backup."
  Write-Host "Keep the original world untouched until a separate backup is verified."
}
catch {
  Write-Host ""
  Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
  if (Test-Path $Root) {
    Write-Host "A partial extraction may exist at $Root. Inspect it before retrying."
  }
  exit 1
}
finally {
  if (Test-Path $Zip) {
    Write-Host ""
    Write-Host "Downloaded ZIP retained at: $Zip"
  }
}

Write-Host ""
Read-Host "Press Enter to close"
