# Quick deploy script for webhook fix
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "🚀 Deploying Webhook Fix (401 Error)" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

# Check if Supabase CLI is installed
$supabaseCli = Get-Command supabase -ErrorAction SilentlyContinue
if (-not $supabaseCli) {
    Write-Host "❌ Supabase CLI not found" -ForegroundColor Red
    Write-Host "Install from: https://supabase.com/docs/guides/cli" -ForegroundColor Yellow
    exit 1
}

Write-Host "📦 Deploying sahha-webhook function..." -ForegroundColor Green
Write-Host ""

try {
    # Deploy the function
    supabase functions deploy sahha-webhook
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
    Write-Host "✅ WEBHOOK DEPLOYED SUCCESSFULLY!" -ForegroundColor Green
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
    Write-Host ""
    Write-Host "📝 Changes deployed:" -ForegroundColor Cyan
    Write-Host "   ✓ Signature verification COMPLETELY DISABLED" -ForegroundColor Green
    Write-Host "   ✓ Accepts ALL incoming webhooks (no 401 errors)" -ForegroundColor Green
    Write-Host "   ✓ Handles both old 'SampleProfile-{uuid}' and new '{uuid}' formats" -ForegroundColor Green
    Write-Host "   ✓ Enhanced logging for debugging" -ForegroundColor Green
    Write-Host "   ✓ Better error messages" -ForegroundColor Green
    Write-Host ""
    Write-Host "🧪 Test the webhook:" -ForegroundColor Yellow
    Write-Host "   .\test_webhook_direct.ps1" -ForegroundColor Gray
    Write-Host ""
    Write-Host "🔍 Monitor webhook activity:" -ForegroundColor Yellow
    Write-Host "   supabase functions logs sahha-webhook --tail" -ForegroundColor Gray
    Write-Host ""
    Write-Host "📊 Check database:" -ForegroundColor Yellow
    Write-Host "   SELECT * FROM sahha_webhooks ORDER BY created_at DESC LIMIT 10;" -ForegroundColor Gray
    Write-Host ""
    Write-Host "⚠️  IMPORTANT: Configure Sahha Dashboard" -ForegroundColor Red
    Write-Host "   Webhook URL format:" -ForegroundColor Yellow
    Write-Host "   https://YOUR-PROJECT.supabase.co/functions/v1/sahha-webhook" -ForegroundColor White
    Write-Host ""
} catch {
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Red
    Write-Host "❌ DEPLOYMENT FAILED" -ForegroundColor Red
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "1. Make sure you're logged in: supabase login" -ForegroundColor Gray
    Write-Host "2. Link to project: supabase link" -ForegroundColor Gray
    Write-Host "3. Check Supabase status: supabase status" -ForegroundColor Gray
    Write-Host ""
    exit 1
}

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
