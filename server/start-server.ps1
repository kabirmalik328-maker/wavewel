# Helper script to install dependencies and start the Sahha backend in dev mode
# Usage: Open PowerShell in this folder and run: .\start-server.ps1

$ErrorActionPreference = 'Stop'

# Ensure script runs from its own directory (so running from project root works)
try {
    if ($PSScriptRoot) { Set-Location $PSScriptRoot }
    else { Set-Location (Split-Path -Parent $MyInvocation.MyCommand.Definition) }
} catch {
    Write-Host "Failed to set location to script directory: $_" -ForegroundColor Yellow
}

if (-not (Test-Path -Path .env -PathType Leaf)) {
    if (Test-Path -Path .env.example) {
        Write-Host "Creating .env from .env.example (please edit with real secrets)"
        Copy-Item .env.example .env -Force
    } else {
        Write-Host ".env.example not found. Please create a .env file with required variables." -ForegroundColor Yellow
    }
} else {
    Write-Host ".env already exists; skipping creation." -ForegroundColor Green
}

# Quick check for placeholder values in .env
try {
    $envText = Get-Content -Path .env -Raw -ErrorAction SilentlyContinue
    if ($envText -match 'your-client-id|your-client-secret|your-service-role-key') {
        Write-Host "Warning: .env contains placeholder values. Replace them with real Sahha/Supabase credentials." -ForegroundColor Yellow
    }
} catch {}

Write-Host "Installing npm dependencies..."
npm install

Write-Host "Starting server in dev mode (nodemon)..."
npm run dev
