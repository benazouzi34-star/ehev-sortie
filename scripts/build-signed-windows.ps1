[CmdletBinding()]
param(
  [string]$Subject = "EHEV Sortie",
  [string]$PfxPassword,
  [switch]$KeepCertificate
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $PSScriptRoot
Set-Location $scriptDir

if (-not $PfxPassword) {
  $PfxPassword = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
}

$securePassword = ConvertTo-SecureString $PfxPassword -AsPlainText -Force
$certificateName = "EHEV Sortie self-signed code certificate"
$certificate = New-SelfSignedCertificate `
  -Type CodeSigningCert `
  -Subject "CN=$Subject" `
  -FriendlyName $certificateName `
  -CertStoreLocation "Cert:\CurrentUser\My" `
  -NotAfter (Get-Date).AddYears(3) `
  -KeyAlgorithm RSA `
  -KeyLength 4096

$pfxPath = Join-Path $scriptDir "EHEV-Sortie-CodeSigning.pfx"
$cerPath = Join-Path $scriptDir "EHEV-Sortie-CodeSigning.cer"

Export-PfxCertificate -Cert $certificate -FilePath $pfxPath -Password $securePassword | Out-Null
Export-Certificate -Cert $certificate -FilePath $cerPath | Out-Null

Write-Host "Certificate generated."
Write-Host "PFX: $pfxPath"
Write-Host "Public certificate: $cerPath"
Write-Host "Install the .cer certificate as Trusted Root only on machines you control."

npm install
$env:CSC_LINK = $pfxPath
$env:CSC_KEY_PASSWORD = $PfxPassword
npm run build:win

Write-Host "PFX password: $PfxPassword"
Write-Host "Keep this password private."

if (-not $KeepCertificate) {
  Write-Host "Remove the PFX after copying it to a secure location: Remove-Item `"$pfxPath`""
}
