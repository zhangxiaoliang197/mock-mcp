# Start the mock MCP service (default port 10300).
# Prefers a local .venv / venv; otherwise falls back to python on PATH.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$candidates = @(
  (Join-Path $PSScriptRoot '.venv\Scripts\python.exe'),
  (Join-Path $PSScriptRoot 'venv\Scripts\python.exe')
)
$py = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $py) {
  $cmd = Get-Command python -ErrorAction SilentlyContinue
  if (-not $cmd) {
    throw 'python not found. Install Python 3.10+ then run: pip install -r requirements.txt'
  }
  $py = $cmd.Source
}

if (-not $env:PORT) { $env:PORT = '10300' }

# Dependency check: fail with a clear hint instead of ModuleNotFoundError.
& $py -c "import fastapi, uvicorn" 2>$null
if ($LASTEXITCODE -ne 0) {
  throw "Missing dependencies for $py . Run: `"$py`" -m pip install -r requirements.txt"
}

Write-Host "Starting mock-defense-mcp on port $env:PORT (python: $py)" -ForegroundColor Cyan
& $py main.py
