param([switch]$Apply)

$ErrorActionPreference = 'Stop'
$workspaceRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$targets = @()
foreach ($relative in @('backend/app', 'backend/tests', 'database/migrations', 'database/tests', 'scripts')) {
    $source = Join-Path $workspaceRoot $relative
    $targets += @(Get-ChildItem -LiteralPath $source -Directory -Recurse -Force |
        Where-Object { $_.Name -in @('__pycache__', '.pytest_cache') -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        ForEach-Object { $_.FullName })
}
$pytestCache = Join-Path $workspaceRoot 'backend/.pytest_cache'
if (Test-Path -LiteralPath $pytestCache) { $targets += $pytestCache }
foreach ($target in ($targets | Sort-Object -Unique)) {
    $resolved = (Resolve-Path -LiteralPath $target).Path
    if (-not $resolved.StartsWith($workspaceRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Target outside workspace: $resolved"
    }
    if ($resolved -match '[\\/]\.(git|venv)([\\/]|$)') { throw "Protected target: $resolved" }
    if ($Apply) { Remove-Item -LiteralPath $resolved -Recurse -Force }
    [pscustomobject]@{ Path = $resolved; Removed = [bool]$Apply }
}
# SDK, dependency caches, build output, secrets, databases and runtime logs are deliberately retained.
