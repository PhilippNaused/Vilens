#Requires -Version 7.4

[CmdletBinding()]
param (
  # The name of the project to test
  [Parameter(Position = 0)]
  [ValidateSet('Moq', 'Autofac', 'Serilog', 'NUnit', 'Bshox')]
  [string[]]$Targets = @('Moq', 'Autofac', 'Serilog', 'NUnit', 'Bshox'),

  [Parameter()]
  [ValidateSet('Debug', 'Release')]
  [string]$Configuration = 'Debug',

  [Parameter()]
  [ValidateSet('Debug', 'Release')]
  [string]$TargetConfiguration = 'Release',

  [Parameter()]
  [string]$Features = 'All',

  [Parameter()]
  [switch]$NoCleanup
)

$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true
Set-StrictMode -Version 3.0

if (-not $Targets) {
  throw "No targets specified"
}

$Version = "0.0.0-Dev.$(Get-Date -Format 'yyyyMMddHHmmss')"

.\Pack.ps1 -Configuration $Configuration -Version $Version

try {
  $Time = Get-Date

  foreach ($Target in $Targets) {
    .\Tests\Integration\Run-Test.ps1 -Target $Target -Version $Version -Configuration $TargetConfiguration -Features $Features -NoCleanup:$NoCleanup
  }

  $Time = (Get-Date) - $Time
  Write-Output "Tests completed in $Time"
}
finally {
  $GlobalNuGetCache = dotnet nuget locals -l global-packages
  $GlobalNuGetCache = Get-Item $GlobalNuGetCache.Substring("global-packages: ".Length)
  $PackageDir = Join-Path $GlobalNuGetCache "vilens.msbuild"
  if (Test-Path $PackageDir) {
    $Packages = Get-ChildItem -Path $PackageDir -Filter "0.0.0-Dev.*" -Directory
    $Packages | Remove-Item -Recurse -Force -ErrorAction "Continue"
  }
}
