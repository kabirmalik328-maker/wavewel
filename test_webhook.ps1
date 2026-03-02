# Sahha Webhook Test Script
# Run this to test if your webhook is working

Write-Host "=== Sahha Webhook Test ===" -ForegroundColor Cyan
Write-Host ""

# Your webhook URL
$webhookUrl = "https://riecxbsnasrfsatbuvfb.supabase.co/functions/v1/sahha-webhook"

# Test data
$profileId = "SampleProfile-7f1f5c5ef-4dd6-4a66-8064-c5020466a455"

# Headers
$headers = @{
    "X-External-Id" = $profileId
    "X-Event-Type" = "test.event"
    "X-Signature" = "test_signature"
    "Content-Type" = "application/json"
}

# Body
$body = @{
    event = "test"
    message = "Testing webhook from PowerShell"
    timestamp = (Get-Date).ToString("o")
    profile_id = $profileId
    test_data = @{
        health_score = 85
        sleep_hours = 7.5
        steps = 10000
    }
} | ConvertTo-Json -Depth 10

Write-Host "Sending request to: $webhookUrl" -ForegroundColor Yellow
Write-Host "Profile ID: $profileId" -ForegroundColor Yellow
Write-Host ""

try {
    # Send request
    $response = Invoke-RestMethod -Method POST -Uri $webhookUrl -Headers $headers -Body $body -ErrorAction Stop
    
    Write-Host "✅ SUCCESS!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Response:" -ForegroundColor Green
    $response | ConvertTo-Json -Depth 10 | Write-Host
    Write-Host ""
    Write-Host "Webhook is working! Check your Supabase dashboard:" -ForegroundColor Green
    Write-Host "1. Edge Functions > sahha-webhook > Logs" -ForegroundColor White
    Write-Host "2. Table Editor > sahha_webhooks" -ForegroundColor White
    
} catch {
    Write-Host "❌ ERROR!" -ForegroundColor Red
    Write-Host ""
    
    if ($_.Exception.Response) {
        $statusCode = $_.Exception.Response.StatusCode.value__
        Write-Host "Status Code: $statusCode" -ForegroundColor Red
        
        # Read error response
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $errorBody = $reader.ReadToEnd()
        Write-Host "Error Response: $errorBody" -ForegroundColor Red
        
        # Troubleshooting hints
        Write-Host ""
        Write-Host "Troubleshooting:" -ForegroundColor Yellow
        
        switch ($statusCode) {
            400 { 
                Write-Host "- Check if headers are correct (X-External-Id, X-Event-Type, X-Signature)" -ForegroundColor Yellow
                Write-Host "- Check if body is valid JSON" -ForegroundColor Yellow
            }
            401 { 
                Write-Host "- Signature verification failed" -ForegroundColor Yellow
                Write-Host "- Check SAHHA_WEBHOOK_SECRET in Supabase environment variables" -ForegroundColor Yellow
            }
            404 { 
                Write-Host "- Function not deployed or URL incorrect" -ForegroundColor Yellow
                Write-Host "- Deploy using: WEBHOOK_MANUAL_DEPLOY.md instructions" -ForegroundColor Yellow
            }
            500 { 
                Write-Host "- Check Edge Function logs in Supabase dashboard" -ForegroundColor Yellow
                Write-Host "- Check if sahha_webhooks table exists" -ForegroundColor Yellow
            }
        }
    } else {
        Write-Host $_.Exception.Message -ForegroundColor Red
        Write-Host ""
        Write-Host "Possible issues:" -ForegroundColor Yellow
        Write-Host "- No internet connection" -ForegroundColor Yellow
        Write-Host "- Webhook URL incorrect" -ForegroundColor Yellow
        Write-Host "- Function not deployed" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=== Test Complete ===" -ForegroundColor Cyan
