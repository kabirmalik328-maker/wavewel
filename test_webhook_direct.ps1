# Test webhook endpoint directly
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "🧪 Testing Sahha Webhook Endpoint" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

# Get Supabase project URL
$projectUrl = Read-Host "Enter your Supabase project URL (e.g., https://xxxxx.supabase.co)"
if ([string]::IsNullOrWhiteSpace($projectUrl)) {
    Write-Host "❌ Project URL required" -ForegroundColor Red
    exit 1
}

$webhookUrl = "$projectUrl/functions/v1/sahha-webhook"
Write-Host "🎯 Webhook URL: $webhookUrl" -ForegroundColor Green
Write-Host ""

# Test payload
$testPayload = @{
    event = "test"
    data = @{
        score = 85
        timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
    }
} | ConvertTo-Json

Write-Host "📤 Sending test webhook..." -ForegroundColor Yellow
Write-Host "Payload: $testPayload" -ForegroundColor Gray
Write-Host ""

try {
    $response = Invoke-WebRequest `
        -Uri $webhookUrl `
        -Method POST `
        -Headers @{
            "Content-Type" = "application/json"
            "X-Signature" = "test"
            "X-External-Id" = "54629657-2b54-4a25-ba79-ee0da7e3368b"
            "X-Event-Type" = "test.event"
        } `
        -Body $testPayload `
        -UseBasicParsing

    Write-Host "✅ SUCCESS!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Status Code: $($response.StatusCode)" -ForegroundColor Cyan
    Write-Host "Response:" -ForegroundColor Cyan
    Write-Host $response.Content -ForegroundColor White
    Write-Host ""
    
    if ($response.StatusCode -eq 200) {
        Write-Host "🎉 Webhook is accepting requests!" -ForegroundColor Green
        Write-Host ""
        Write-Host "✓ No 401 errors" -ForegroundColor Green
        Write-Host "✓ Signature verification disabled" -ForegroundColor Green
        Write-Host "✓ Ready to receive Sahha webhooks" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ FAILED!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error: $_" -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $statusCode = $_.Exception.Response.StatusCode.value__
        Write-Host "Status Code: $statusCode" -ForegroundColor Red
        
        if ($statusCode -eq 401) {
            Write-Host ""
            Write-Host "🔴 401 UNAUTHORIZED ERROR DETECTED!" -ForegroundColor Red
            Write-Host ""
            Write-Host "This means the webhook function is still rejecting requests." -ForegroundColor Yellow
            Write-Host "Possible causes:" -ForegroundColor Yellow
            Write-Host "  1. Function not deployed yet" -ForegroundColor Gray
            Write-Host "  2. Signature verification still enabled" -ForegroundColor Gray
            Write-Host "  3. Supabase auth misconfiguration" -ForegroundColor Gray
            Write-Host ""
            Write-Host "Solutions:" -ForegroundColor Cyan
            Write-Host "  1. Deploy the function: ./deploy_webhook_fix.ps1" -ForegroundColor Gray
            Write-Host "  2. Check function logs: supabase functions logs sahha-webhook" -ForegroundColor Gray
        }
    }
    
    exit 1
}

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "1. Check Supabase logs: supabase functions logs sahha-webhook --tail" -ForegroundColor Gray
Write-Host "2. Verify database: SELECT * FROM sahha_webhooks ORDER BY created_at DESC LIMIT 5;" -ForegroundColor Gray
Write-Host "3. Configure Sahha Dashboard webhook URL to: $webhookUrl" -ForegroundColor Gray
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
