# 自动创建 Supabase Storage Bucket

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  创建 Storage Bucket" -ForegroundColor Cyan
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

# 创建 Bucket
Write-Host "创建 'assessment-reports' bucket..." -ForegroundColor Cyan

$bucketData = @{
    id = "assessment-reports"
    name = "assessment-reports"
    public = $false
    file_size_limit = 10485760  # 10 MB
    allowed_mime_types = @("text/plain", "application/pdf")
} | ConvertTo-Json

try {
    $createUrl = "$supabaseUrl/storage/v1/bucket"
    
    $response = Invoke-RestMethod -Uri $createUrl `
        -Method Post `
        -Headers @{
            "apikey" = $supabaseKey
            "Authorization" = "Bearer $supabaseKey"
            "Content-Type" = "application/json"
        } `
        -Body $bucketData

    Write-Host "✅ Bucket 创建成功!" -ForegroundColor Green
    Write-Host "   名称: assessment-reports" -ForegroundColor White
    Write-Host "   类型: Private" -ForegroundColor White
    Write-Host "   大小限制: 10 MB" -ForegroundColor White
    Write-Host ""
    Write-Host "现在可以重新测试 PDF 生成功能:" -ForegroundColor Yellow
    Write-Host "  .\test-pdf-generation.ps1" -ForegroundColor Cyan

} catch {
    $errorMessage = $_.Exception.Message
    
    if ($errorMessage -like "*already exists*" -or $errorMessage -like "*Duplicate*") {
        Write-Host "ℹ️  Bucket 已存在" -ForegroundColor Yellow
        Write-Host "   无需重复创建" -ForegroundColor White
    } else {
        Write-Host "✗ 创建失败: $errorMessage" -ForegroundColor Red
        Write-Host ""
        Write-Host "请手动创建 Bucket:" -ForegroundColor Yellow
        Write-Host "1. 访问: https://app.supabase.com" -ForegroundColor Cyan
        Write-Host "2. 选择您的项目" -ForegroundColor Cyan
        Write-Host "3. 进入 Storage 页面" -ForegroundColor Cyan
        Write-Host "4. 点击 'New bucket'" -ForegroundColor Cyan
        Write-Host "5. 名称: assessment-reports" -ForegroundColor Cyan
        Write-Host "6. 类型: Private" -ForegroundColor Cyan
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
