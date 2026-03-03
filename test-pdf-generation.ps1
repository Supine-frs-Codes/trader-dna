# 测试 PDF 生成功能

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  测试 PDF 生成功能" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 读取 .env 文件
if (-not (Test-Path ".env")) {
    Write-Host "✗ 错误: 找不到 .env 文件" -ForegroundColor Red
    exit 1
}

$envContent = Get-Content ".env" -Raw
$supabaseUrl = if ($envContent -match 'SUPABASE_URL=(.+)') { $matches[1].Trim() } else { $null }
$supabaseAnonKey = if ($envContent -match 'SUPABASE_ANON_KEY=(.+)') { $matches[1].Trim() } else { $null }

if (-not $supabaseUrl -or -not $supabaseAnonKey) {
    Write-Host "✗ 错误: 无法从 .env 读取 Supabase 配置" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Supabase URL: $supabaseUrl" -ForegroundColor Green
Write-Host ""

# 构造测试数据
$testData = @{
    name = "测试用户"
    wechat = "test_" + (Get-Date -Format "HHmmss")
    scores = @{
        R = 60
        E = 75
        L = 68
        F = 82
        A = 68
    }
    persona = "交易小白·潜力股"
} | ConvertTo-Json -Depth 10

Write-Host "发送测试请求..." -ForegroundColor Cyan
Write-Host "测试数据:" -ForegroundColor Yellow
Write-Host $testData -ForegroundColor Gray
Write-Host ""

try {
    $apiUrl = "$supabaseUrl/functions/v1/submit-assessment"
    
    $response = Invoke-RestMethod -Uri $apiUrl `
        -Method Post `
        -Headers @{
            "Content-Type" = "application/json"
            "apikey" = $supabaseAnonKey
            "Authorization" = "Bearer $supabaseAnonKey"
        } `
        -Body $testData

    Write-Host "✓ 请求成功" -ForegroundColor Green
    Write-Host ""
    Write-Host "响应数据:" -ForegroundColor Yellow
    Write-Host "  Success: $($response.success)" -ForegroundColor White
    Write-Host "  Report ID: $($response.reportId)" -ForegroundColor White
    Write-Host "  Message: $($response.message)" -ForegroundColor White
    
    if ($response.errors) {
        Write-Host "  Errors:" -ForegroundColor Red
        $response.errors | ForEach-Object {
            Write-Host "    - $_" -ForegroundColor Red
        }
    }
    
    Write-Host ""
    Write-Host "等待 5 秒后检查结果..." -ForegroundColor Cyan
    Start-Sleep -Seconds 5
    
    # 检查数据库记录
    Write-Host ""
    Write-Host "检查数据库记录..." -ForegroundColor Cyan
    
    $checkUrl = "$supabaseUrl/rest/v1/assessments?report_id=eq.$($response.reportId)&select=*"
    
    $record = Invoke-RestMethod -Uri $checkUrl `
        -Method Get `
        -Headers @{
            "apikey" = $supabaseAnonKey
            "Authorization" = "Bearer $supabaseAnonKey"
        }
    
    if ($record -and $record.Count -gt 0) {
        $r = $record[0]
        Write-Host ""
        Write-Host "数据库记录:" -ForegroundColor Yellow
        Write-Host "  Report ID: $($r.report_id)" -ForegroundColor White
        Write-Host "  微信号: $($r.wechat)" -ForegroundColor White
        Write-Host "  画像: $($r.persona)" -ForegroundColor White
        Write-Host "  PDF 已生成: $($r.pdf_generated)" -ForegroundColor $(if ($r.pdf_generated) { "Green" } else { "Red" })
        Write-Host "  PDF URL: $($r.pdf_url)" -ForegroundColor White
        Write-Host "  企业微信已通知: $($r.wecom_notified)" -ForegroundColor $(if ($r.wecom_notified) { "Green" } else { "Red" })
        Write-Host ""
        
        if ($r.pdf_generated -and $r.pdf_url) {
            Write-Host "✅ PDF 生成成功!" -ForegroundColor Green
            Write-Host "   下载链接: $($r.pdf_url)" -ForegroundColor Cyan
        } else {
            Write-Host "⚠️  PDF 未生成或 URL 为空" -ForegroundColor Yellow
            Write-Host "   请检查 Edge Function 日志" -ForegroundColor Yellow
        }
        
        if ($r.wecom_notified) {
            Write-Host "✅ 企业微信通知已发送" -ForegroundColor Green
        } else {
            Write-Host "⚠️  企业微信通知未发送" -ForegroundColor Yellow
        }
    } else {
        Write-Host "✗ 未找到数据库记录" -ForegroundColor Red
    }

} catch {
    Write-Host "✗ 请求失败" -ForegroundColor Red
    Write-Host "错误: $($_.Exception.Message)" -ForegroundColor Red
    
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "响应内容: $responseBody" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "提示: 查看 Edge Function 日志以获取详细信息" -ForegroundColor Yellow
Write-Host "  Supabase Dashboard > Edge Functions > submit-assessment > Logs" -ForegroundColor Cyan
