# 检查 PDF 生成状态的脚本

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  检查 PDF 生成状态" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 读取 .env 文件
if (-not (Test-Path ".env")) {
    Write-Host "✗ 错误: 找不到 .env 文件" -ForegroundColor Red
    exit 1
}

$envContent = Get-Content ".env" -Raw
$supabaseUrl = if ($envContent -match 'SUPABASE_URL=(.+)') { $matches[1].Trim() } else { $null }
$supabaseKey = if ($envContent -match 'SUPABASE_SERVICE_ROLE_KEY=(.+)') { $matches[1].Trim() } else { $null }

if (-not $supabaseUrl -or -not $supabaseKey) {
    Write-Host "✗ 错误: 无法从 .env 读取 Supabase 配置" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Supabase URL: $supabaseUrl" -ForegroundColor Green
Write-Host ""

# 查询最新的评估记录
Write-Host "查询最新评估记录..." -ForegroundColor Cyan

$query = @"
SELECT 
    report_id,
    wechat,
    persona,
    pdf_generated,
    pdf_url,
    wecom_notified,
    created_at
FROM assessments
ORDER BY created_at DESC
LIMIT 1
"@

$body = @{
    query = $query
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "$supabaseUrl/rest/v1/rpc/exec_sql" `
        -Method Post `
        -Headers @{
            "apikey" = $supabaseKey
            "Authorization" = "Bearer $supabaseKey"
            "Content-Type" = "application/json"
        } `
        -Body $body

    Write-Host ""
    Write-Host "最新记录:" -ForegroundColor Yellow
    Write-Host "  Report ID: $($response.report_id)" -ForegroundColor White
    Write-Host "  微信号: $($response.wechat)" -ForegroundColor White
    Write-Host "  画像: $($response.persona)" -ForegroundColor White
    Write-Host "  PDF 已生成: $($response.pdf_generated)" -ForegroundColor $(if ($response.pdf_generated) { "Green" } else { "Red" })
    Write-Host "  PDF URL: $($response.pdf_url)" -ForegroundColor White
    Write-Host "  企业微信已通知: $($response.wecom_notified)" -ForegroundColor $(if ($response.wecom_notified) { "Green" } else { "Red" })
    Write-Host "  创建时间: $($response.created_at)" -ForegroundColor White
    Write-Host ""

    if (-not $response.pdf_generated) {
        Write-Host "⚠️  PDF 未生成，请检查 Edge Function 日志" -ForegroundColor Yellow
    }

    if (-not $response.pdf_url) {
        Write-Host "⚠️  PDF URL 为空" -ForegroundColor Yellow
    }

    if (-not $response.wecom_notified) {
        Write-Host "⚠️  企业微信通知未发送" -ForegroundColor Yellow
    }

} catch {
    Write-Host "✗ 查询失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
