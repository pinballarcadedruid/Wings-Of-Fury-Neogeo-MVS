[CmdletBinding(DefaultParameterSetName='Source')]
param(
    [Parameter(ParameterSetName='Source')][string]$Source = (Join-Path $PSScriptRoot 'wof-wasm-main'),
    [Parameter(ParameterSetName='ADF', Mandatory=$true)][string]$ADF
)
$ErrorActionPreference = 'Stop'
$parameters = @('--source', $Source)
if ($ADF) { $parameters = @('--adf', $ADF) }
& python -B (Join-Path $PSScriptRoot 'wof-neogeo/tools/rebuild.py') @parameters
if ($LASTEXITCODE -ne 0) { throw "ROM build failed ($LASTEXITCODE)" }
