#requires -Version 7.2
<#
.SYNOPSIS
Build and inspect an unsigned Xingdu Launcher HAP in a disposable Git checkout.
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$CommandLineTools,
  [Parameter(Mandatory)][string]$SdkHome,
  [Parameter(Mandatory)][string]$Java21,
  [Parameter(Mandatory)][string]$Java25,
  [Parameter(Mandatory)][string]$Cache,
  [ValidateSet('debug', 'release')][string]$Mode = 'release',
  [switch]$UsePreparedDependencies
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'MyApplication'

function Invoke-CheckedTool([string]$File, [string[]]$Arguments) {
  & $File @Arguments
  if ($LASTEXITCODE -ne 0) { throw "$File exited with $LASTEXITCODE" }
}
function Get-RequiredFile([string]$File) {
  if (-not (Test-Path -LiteralPath $File -PathType Leaf)) { throw "Missing file $File" }
  return (Get-Item -LiteralPath $File).FullName
}
function Set-LocalInput([string]$File, [string]$Value) {
  if (Test-Path -LiteralPath $File) {
    $text = [IO.File]::ReadAllText($File).Replace("`r`n", "`n")
    if ($text -cne $Value.Replace("`r`n", "`n")) { throw "Existing settings differ. Use a fresh checkout to preserve $File" }
    return
  }
  [IO.File]::WriteAllText($File, $Value, [Text.UTF8Encoding]::new($false))
}

# Only affect the process running this script. Never overwrite local signing settings.
$previous = @{}
$keys = @('JAVA_HOME', 'AMCL_COMPAT_JAVA_HOME', 'PATH', 'DEVECO_SDK_HOME', 'OHOS_LLVM_READELF',
  'AMCL_GAME_COMPAT_INPUTS', 'AMCL_RUN_DIR', 'AMCL_BUILD_DIR', 'AMCL_PYTHON', 'AMCL_OHPM',
  'AMCL_HVIGORW', 'PYTHONUTF8', 'PYTHONDONTWRITEBYTECODE', 'GIT_LFS_SKIP_SMUDGE')
foreach ($key in $keys) { $previous[$key] = [Environment]::GetEnvironmentVariable($key, 'Process') }
Push-Location -LiteralPath $root
try {
  $bin = Join-Path (Resolve-Path -LiteralPath $CommandLineTools).Path 'bin'
  $env:AMCL_HVIGORW = Get-RequiredFile (Join-Path $bin 'hvigorw.bat')
  $env:AMCL_OHPM = Get-RequiredFile (Join-Path $bin 'ohpm.bat')
  $env:JAVA_HOME = (Resolve-Path -LiteralPath $Java21).Path
  $env:AMCL_COMPAT_JAVA_HOME = (Resolve-Path -LiteralPath $Java25).Path
  foreach ($jdk in $env:JAVA_HOME, $env:AMCL_COMPAT_JAVA_HOME) {
    $null = Get-RequiredFile (Join-Path $jdk 'bin/javac.exe')
  }
  $env:DEVECO_SDK_HOME = (Resolve-Path -LiteralPath $SdkHome).Path
  $env:OHOS_LLVM_READELF = Get-RequiredFile (Join-Path $env:DEVECO_SDK_HOME 'default/openharmony/native/llvm/bin/llvm-readelf.exe')
  $env:PATH = "$(Join-Path $env:JAVA_HOME 'bin');$bin;$env:PATH"
  $env:AMCL_PYTHON = (Get-Command python -CommandType Application | Select-Object -First 1).Source
  $env:PYTHONUTF8 = '1'
  $env:PYTHONDONTWRITEBYTECODE = '1'
  $env:GIT_LFS_SKIP_SMUDGE = '1'
  $cacheRoot = [IO.Path]::GetFullPath($Cache, $root).TrimEnd('\', '/')
  if ($cacheRoot -eq $root -or $cacheRoot.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Cache must be outside the repository.'
  }
  $env:AMCL_GAME_COMPAT_INPUTS = Join-Path $cacheRoot 'compat'
  $env:AMCL_BUILD_DIR = Join-Path $cacheRoot 'build'
  $env:AMCL_RUN_DIR = Join-Path $cacheRoot ('runs/' + [guid]::NewGuid().ToString('N'))
  foreach ($dir in $env:AMCL_GAME_COMPAT_INPUTS, $env:AMCL_RUN_DIR, $env:AMCL_BUILD_DIR) {
    $null = [IO.Directory]::CreateDirectory($dir)
  }
  Invoke-CheckedTool 'node' @('tools/verify.mjs')
  Set-Location -LiteralPath $app
  $template = [IO.File]::ReadAllText((Join-Path $app 'build-profile.json5.template'))
  if (($template | ConvertFrom-Json).app.signingConfigs.Count -ne 0) { throw 'This helper is for unsigned builds only.' }
  Set-LocalInput (Join-Path $app 'build-profile.json5') $template
  Set-LocalInput (Join-Path $app 'local.properties') ("hwsdk.dir=" + $env:DEVECO_SDK_HOME.Replace('\', '/') + "`n")
  $compat = @('-B', 'scripts/prepare-game-compat-inputs.py', '--output', $env:AMCL_GAME_COMPAT_INPUTS)
  if ($UsePreparedDependencies) {
    Invoke-CheckedTool 'node' @('scripts/check-mobilegl-build-contract.mjs', '--prepare', '--product', 'default')
    Invoke-CheckedTool 'node' @('scripts/prepare-public-deps.mjs', '--check')
    if (-not (Test-Path -LiteralPath 'oh_modules/.ohpm')) { throw 'Prepared ohpm dependencies are missing.' }
  } else {
    Invoke-CheckedTool 'node' @('scripts/prepare-public-deps.mjs')
    $compat += '--download'
    Invoke-CheckedTool $env:AMCL_OHPM @('install', '--all')
  }
  Invoke-CheckedTool $env:AMCL_PYTHON $compat
  Invoke-CheckedTool $env:AMCL_HVIGORW @('assembleHap', '--mode', 'module', '-p', 'product=default', '-p', "buildMode=$Mode", '--no-daemon')
  $hap = Get-RequiredFile (Join-Path $app 'entry/build/default/outputs/default/entry-default-unsigned.hap')
  Invoke-CheckedTool 'node' @('scripts/check-product-contract.mjs', '--product', 'default', '--hap', $hap)
  Invoke-CheckedTool 'node' @('scripts/check-hap-native-providers.mjs', '--root', $app, '--product', 'default', '--mode', $Mode, '--hap', $hap, '--out', (Join-Path $env:AMCL_RUN_DIR 'providers.json'))
  Invoke-CheckedTool 'node' @('scripts/check-sdl3-artifact.mjs', '--hap', $hap)
  Invoke-CheckedTool 'node' @('scripts/check-lwjgl-target-manifest.mjs', '--hap', $hap)
  Invoke-CheckedTool 'node' @('scripts/test-offline-appearance-real-authlib.mjs', '--hap', $hap)
  Invoke-CheckedTool $env:AMCL_PYTHON @('-B', '../tools/check-package.py', $hap, $Mode)
  Write-Host "Unsigned $Mode HAP checked at $hap"
} finally {
  Pop-Location
  foreach ($key in $keys) { [Environment]::SetEnvironmentVariable($key, $previous[$key], 'Process') }
}
