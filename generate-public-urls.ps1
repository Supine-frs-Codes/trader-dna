# 为所有文件生成公开 URL（备用方案）

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  生成公开 URL" -ForegroundColor Cyan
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

$queryUrl = "$supabaseUrl/rest/v1/assessments?pdf_generated=eq.true&pdf_url=is.null&select=report_id,wechat,persona"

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
        
        # 生成公开 URL（不需要签名）
        $fileName = "reports/$($record.report_id).txt"
        $publicUrl = "$supabaseUrl/storage/v1/object/public/assessment-reports/$fileName"
        
        Write-Host "  生成的 URL: $publicUrl" -ForegroundColor Gray
        
        # 更新数据库
        $updateBody = @{
            pdf_url = $publicUrl
        } | ConvertTo-Json
        
        $updateUrl = "$supabaseUrl/rest/v1/assessments?report_id=eq.$($record.report_id)"
        
        try {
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
        } catch {
            Write-Host "  ✗ 更新失败: $($_.Exception.Message)" -ForegroundColor Red
        }
        
        Write-Host ""
    }

    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "✅ 修复完成！" -ForegroundColor Green
    Write-Host ""
    Write-Host "⚠️  注意: 使用的是公开 URL" -ForegroundColor Yellow
    Write-Host "   如果 Bucket 是 Private，需要将其改为 Public" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "将 Bucket 改为 Public 的步骤:" -ForegroundColor Cyan
    Write-Host "1. 访问 Supabase Dashboard > Storage" -ForegroundColor White
    Write-Host "2. 点击 assessment-reports bucket" -ForegroundColor White
    Write-Host "3. 点击右上角的设置图标" -ForegroundColor White
    Write-Host "4. 勾选 'Public bucket'" -ForegroundColor White
    Write-Host "5. 保存" -ForegroundColor White

} catch {
    Write-Host "✗ 查询失败: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
