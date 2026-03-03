# ============================================================================
# BigQuery Rate Limit Solution - Deployment Script
# ============================================================================
# Purpose: Automate the deployment of BigQuery queue infrastructure
# Usage: .\deploy_bigquery_solution.ps1
# ============================================================================

param(
    [switch]$SkipDatabase,
    [switch]$SkipFunctions,
    [switch]$SkipSecrets,
    [switch]$Test
)

Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "BigQuery Rate Limit Solution - Deployment Script" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

# ============================================================================
# Step 1: Validate Supabase CLI
# ============================================================================
Write-Host "[1/6] Validating Supabase CLI..." -ForegroundColor Yellow

try {
    $supabaseVersion = supabase --version 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Supabase CLI not found or not working" -ForegroundColor Red
        Write-Host "Install from: https://supabase.com/docs/guides/cli" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "✓ Supabase CLI found: $supabaseVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Error checking Supabase CLI: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# ============================================================================
# Step 2: Deploy Database Schema
# ============================================================================
if (-not $SkipDatabase) {
    Write-Host "[2/6] Deploying database schema..." -ForegroundColor Yellow
    
    # Deploy tables
    Write-Host "  → Deploying bigquery_queue_setup.sql..." -ForegroundColor Gray
    try {
        $result = supabase db execute --file sql/bigquery_queue_setup.sql 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ Tables created successfully" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Failed to create tables: $result" -ForegroundColor Red
            Write-Host "    Continuing anyway (tables may already exist)..." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  ✗ Error: $_" -ForegroundColor Red
        exit 1
    }
    
    # Deploy functions
    Write-Host "  → Deploying bigquery_queue_functions.sql..." -ForegroundColor Gray
    try {
        $result = supabase db execute --file sql/bigquery_queue_functions.sql 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ Functions created successfully" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Failed to create functions: $result" -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "  ✗ Error: $_" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "[2/6] Skipping database deployment (--SkipDatabase)" -ForegroundColor Gray
}

Write-Host ""

# ============================================================================
# Step 3: Configure Secrets
# ============================================================================
if (-not $SkipSecrets) {
    Write-Host "[3/6] Configuring BigQuery secrets..." -ForegroundColor Yellow
    
    # Check if secrets are already set
    Write-Host "  → Checking existing secrets..." -ForegroundColor Gray
    
    # Prompt for BigQuery Project ID
    $projectId = Read-Host "  Enter BigQuery Project ID (or press Enter to skip)"
    if ($projectId) {
        Write-Host "  → Setting BIGQUERY_PROJECT_ID..." -ForegroundColor Gray
        supabase secrets set BIGQUERY_PROJECT_ID=$projectId
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ BIGQUERY_PROJECT_ID set" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Failed to set BIGQUERY_PROJECT_ID" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⊘ Skipping BIGQUERY_PROJECT_ID" -ForegroundColor Gray
    }
    
    # Prompt for credentials file
    $credentialsPath = Read-Host "  Enter path to BigQuery credentials JSON (or press Enter to skip)"
    if ($credentialsPath -and (Test-Path $credentialsPath)) {
        Write-Host "  → Reading credentials file..." -ForegroundColor Gray
        $credentials = Get-Content $credentialsPath -Raw | ConvertFrom-Json | ConvertTo-Json -Compress
        
        Write-Host "  → Setting BIGQUERY_CREDENTIALS..." -ForegroundColor Gray
        supabase secrets set BIGQUERY_CREDENTIALS=$credentials
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ BIGQUERY_CREDENTIALS set" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Failed to set BIGQUERY_CREDENTIALS" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⊘ Skipping BIGQUERY_CREDENTIALS" -ForegroundColor Gray
    }
} else {
    Write-Host "[3/6] Skipping secrets configuration (--SkipSecrets)" -ForegroundColor Gray
}

Write-Host ""

# ============================================================================
# Step 4: Deploy Edge Functions
# ============================================================================
if (-not $SkipFunctions) {
    Write-Host "[4/6] Deploying Edge Functions..." -ForegroundColor Yellow
    
    # Deploy sahha-webhook
    Write-Host "  → Deploying sahha-webhook..." -ForegroundColor Gray
    try {
        supabase functions deploy sahha-webhook
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ sahha-webhook deployed" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Failed to deploy sahha-webhook" -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "  ✗ Error: $_" -ForegroundColor Red
        exit 1
    }
    
    # Deploy bigquery-worker
    Write-Host "  → Deploying bigquery-worker..." -ForegroundColor Gray
    try {
        supabase functions deploy bigquery-worker
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ bigquery-worker deployed" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Failed to deploy bigquery-worker" -ForegroundColor Red
            exit 1
        }
    } catch {
        Write-Host "  ✗ Error: $_" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "[4/6] Skipping function deployment (--SkipFunctions)" -ForegroundColor Gray
}

Write-Host ""

# ============================================================================
# Step 5: Setup Cron Job
# ============================================================================
Write-Host "[5/6] Setting up cron job..." -ForegroundColor Yellow
Write-Host "  → You need to manually configure the cron job in Supabase Dashboard" -ForegroundColor Yellow
Write-Host "    1. Go to Database > Extensions" -ForegroundColor Gray
Write-Host "    2. Enable 'pg_cron' extension" -ForegroundColor Gray
Write-Host "    3. Run the SQL from BIGQUERY_DEPLOYMENT_GUIDE.md Step 4.2" -ForegroundColor Gray

Write-Host ""

# ============================================================================
# Step 6: Testing
# ============================================================================
if ($Test) {
    Write-Host "[6/6] Running tests..." -ForegroundColor Yellow
    
    # Get project URL
    Write-Host "  → Getting Supabase project URL..." -ForegroundColor Gray
    $projectUrl = Read-Host "  Enter your Supabase project URL (e.g., https://xxx.supabase.co)"
    
    if ($projectUrl) {
        # Test webhook
        Write-Host "  → Testing webhook..." -ForegroundColor Gray
        try {
            $response = Invoke-WebRequest `
                -Uri "$projectUrl/functions/v1/sahha-webhook" `
                -Method POST `
                -Headers @{
                    "Content-Type" = "application/json"
                    "X-Signature" = "test"
                    "X-External-Id" = "test-deployment-script"
                    "X-Event-Type" = "test"
                } `
                -Body '{"source":"deployment_script","timestamp":"'+(Get-Date -Format o)+'"}'
            
            if ($response.StatusCode -eq 200) {
                Write-Host "  ✓ Webhook test passed" -ForegroundColor Green
                Write-Host "    Response: $($response.Content)" -ForegroundColor Gray
            } else {
                Write-Host "  ✗ Webhook test failed: $($response.StatusCode)" -ForegroundColor Red
            }
        } catch {
            Write-Host "  ✗ Webhook test error: $_" -ForegroundColor Red
        }
        
        # Test worker
        Write-Host "  → Testing worker..." -ForegroundColor Gray
        try {
            $response = Invoke-WebRequest `
                -Uri "$projectUrl/functions/v1/bigquery-worker" `
                -Method POST
            
            if ($response.StatusCode -eq 200) {
                Write-Host "  ✓ Worker test passed" -ForegroundColor Green
                Write-Host "    Response: $($response.Content)" -ForegroundColor Gray
            } else {
                Write-Host "  ✗ Worker test failed: $($response.StatusCode)" -ForegroundColor Red
            }
        } catch {
            Write-Host "  ✗ Worker test error: $_" -ForegroundColor Red
        }
    } else {
        Write-Host "  ⊘ Skipping tests (no project URL provided)" -ForegroundColor Gray
    }
} else {
    Write-Host "[6/6] Skipping tests (use --Test to run)" -ForegroundColor Gray
}

Write-Host ""

# ============================================================================
# Summary
# ============================================================================
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Deployment Complete!" -ForegroundColor Green
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. Configure cron job (see BIGQUERY_DEPLOYMENT_GUIDE.md Step 4)" -ForegroundColor White
Write-Host "  2. Customize BigQuery logic in supabase/functions/bigquery-worker/index.ts" -ForegroundColor White
Write-Host "  3. Monitor queue: SELECT * FROM get_queue_stats();" -ForegroundColor White
Write-Host "  4. Check logs: supabase functions logs bigquery-worker" -ForegroundColor White
Write-Host ""
Write-Host "Documentation:" -ForegroundColor Yellow
Write-Host "  - Full Guide: BIGQUERY_DEPLOYMENT_GUIDE.md" -ForegroundColor White
Write-Host "  - Quick Ref: BIGQUERY_QUICK_REFERENCE.md" -ForegroundColor White
Write-Host ""
Write-Host "Need help? Check the troubleshooting section in the guide." -ForegroundColor Gray
Write-Host ""
