# 修复缺失的 PDF URL

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  修复缺失的 PDF URL" -ForegroundColor Cyan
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

# 查询没有 URL 的记录
Write-Host "查询缺失 URL 的记录..." -ForegroundColor Cyan

$queryUrl = "$supabaseUrl/rest/v1/assessments?pdf_generated=eq.true&pdf_url=is.null&select=report_id,wechat,persona,created_at"

try {
    $records = Invoke-RestMethod -Uri $queryUrl `
        -Method Get `
        -Headers @{
            "apikey" = $supabaseKey
            "Authorization" = "Bearer $supabaseKey"
        }

    if (-not $records -or $records.Count -eq 0) {
        Write-Host "✓ 没有需要修复的记录" -ForegroundColor Green
        exit 0
    }

    Write-Host "找到 $($records.Count) 条需要修复的记录" -ForegroundColor Yellow
    Write-Host ""

    foreach ($record in $records) {
        Write-Host "处理记录: $($record.report_id)" -ForegroundColor Cyan
        Write-Host "  微信号: $($record.wechat)" -ForegroundColor White
        Write-Host "  画像: $($record.persona)" -ForegroundColor White
        
        # 生成签名 URL
        $fileName = "reports/$($record.report_id).txt"
        
        $signedUrlBody = @{
            expiresIn = 31536000  # 1 year in seconds
        } | ConvertTo-Json
        
        $signedUrlUrl = "$supabaseUrl/storage/v1/object/sign/assessment-reports/$fileName"
        
        try {
            $urlResponse = Invoke-RestMethod -Uri $signedUrlUrl `
                -Method Post `
                -Headers @{
                    "apikey" = $supabaseKey
                    "Authorization" = "Bearer $supabaseKey"
                    "Content-Type" = "application/json"
                } `
                -Body $signedUrlBody
            
            if ($urlResponse.signedURL) {
                $fullUrl = "$supabaseUrl/storage/v1$($urlResponse.signedURL)"
                Write-Host "  ✓ 签名 URL 已生成" -ForegroundColor Green
                
                # 更新数据库
                $updateBody = @{
                    pdf_url = $fullUrl
                } | ConvertTo-Json
                
                $updateUrl = "$supabaseUrl/rest/v1/assessments?report_id=eq.$($record.report_id)"
                
                Invoke-RestMethod -Uri $updateUrl `
                    -Method Patch `
                    -Headers @{
                        "apikey" = $supabaseKey
                        "Authorization" = "Bearer $supabaseKey"
                        "Content-Type" = "application/json"
                        "Prefer" = "return=minimal"
                    } `
                    -Body $updateBody | Out-Null
                
                Write-Host "  ✓ 数据库已更新" -ForegroundColor Green
                Write-Host "  URL: $fullUrl" -ForegroundColor Gray
            } else {
                Write-Host "  ✗ 签名 URL 生成失败" -ForegroundColor Red
            }
        } catch {
            Write-Host "  ✗ 处理失败: $($_.Exception.Message)" -ForegroundColor Red
        }
        
        Write-Host ""
    }

    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "✅ 修复完成！" -ForegroundColor Green
    Write-Host ""
    Write-Host "验证修复结果:" -ForegroundColor Yellow
    Write-Host "  .\check-pdf-status.ps1" -ForegroundColor Cyan

} catch {
    Write-Host "✗ 查询失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
