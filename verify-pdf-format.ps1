# 验证 PDF 格式脚本
# 下载 PDF 并检查是否为真实 PDF 格式

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "验证 PDF 格式" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 从环境变量读取配置
$envFile = ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            $key = $matches[1].Trim()
            $value = $matches[2].Trim()
            [Environment]::SetEnvironmentVariable($key, $value, "Process")
        }
    }
}

$supabaseUrl = $env:SUPABASE_URL
$supabaseKey = $env:SUPABASE_SERVICE_ROLE_KEY

if (-not $supabaseUrl -or -not $supabaseKey) {
    Write-Host "❌ 缺少 Supabase 配置" -ForegroundColor Red
    Write-Host "请检查 .env 文件" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Supabase URL: $supabaseUrl" -ForegroundColor Green
Write-Host ""

# 查询最新的 PDF 记录
Write-Host "查询最新的 PDF 记录..." -ForegroundColor Yellow
$queryUrl = "$supabaseUrl/rest/v1/assessments?pdf_generated=eq.true&select=report_id,pdf_url,created_at&order=created_at.desc&limit=1"

try {
    $response = Invoke-RestMethod -Uri $queryUrl -Method Get -Headers @{
        "apikey" = $supabaseKey
        "Authorization" = "Bearer $supabaseKey"
    }

    if ($response.Count -eq 0) {
        Write-Host "❌ 没有找到 PDF 记录" -ForegroundColor Red
        exit 1
    }

    $record = $response[0]
    $pdfUrl = $record.pdf_url
    $reportId = $record.report_id

    Write-Host "✓ 找到记录: $reportId" -ForegroundColor Green
    Write-Host ""

    # 下载 PDF 文件
    Write-Host "下载 PDF 文件..." -ForegroundColor Yellow
    $tempFile = [System.IO.Path]::GetTempFileName()
    
    Invoke-WebRequest -Uri $pdfUrl -OutFile $tempFile

    # 检查文件大小
    $fileSize = (Get-Item $tempFile).Length
    Write-Host "✓ 文件大小: $fileSize bytes" -ForegroundColor Green
    Write-Host ""

    # 读取文件头，检查是否为 PDF
    $bytes = [System.IO.File]::ReadAllBytes($tempFile)
    $header = [System.Text.Encoding]::ASCII.GetString($bytes[0..3])

    Write-Host "文件格式检查:" -ForegroundColor Yellow
    Write-Host "  文件头: $header" -ForegroundColor Gray

    if ($header -eq "%PDF") {
        Write-Host ""
        Write-Host "✅ 这是真实的 PDF 文件!" -ForegroundColor Green
        Write-Host ""
        Write-Host "PDF 特征:" -ForegroundColor Cyan
        Write-Host "  - 文件头: %PDF" -ForegroundColor White
        Write-Host "  - 文件大小: $fileSize bytes (通常 > 50KB)" -ForegroundColor White
        Write-Host "  - 可以用 PDF 阅读器打开" -ForegroundColor White
        Write-Host ""
        Write-Host "✅ PDFShift API 工作正常!" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "⚠️  这是文本格式的 PDF" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "文件特征:" -ForegroundColor Cyan
        Write-Host "  - 文件头: $header" -ForegroundColor White
        Write-Host "  - 文件大小: $fileSize bytes (通常 < 5KB)" -ForegroundColor White
        Write-Host "  - 需要用文本编辑器打开" -ForegroundColor White
        Write-Host ""
        Write-Host "可能的原因:" -ForegroundColor Yellow
        Write-Host "  1. PDF_API_KEY 未配置" -ForegroundColor Gray
        Write-Host "  2. PDFShift API 调用失败" -ForegroundColor Gray
        Write-Host "  3. 系统回退到文本 PDF" -ForegroundColor Gray
        Write-Host ""
        Write-Host "请检查 Edge Function 日志:" -ForegroundColor Cyan
        Write-Host "  Supabase Dashboard > Edge Functions > submit-assessment > Logs" -ForegroundColor White
    }

    Write-Host ""
    Write-Host "下载链接:" -ForegroundColor Cyan
    Write-Host "  $pdfUrl" -ForegroundColor White
    Write-Host ""
    Write-Host "临时文件位置:" -ForegroundColor Gray
    Write-Host "  $tempFile" -ForegroundColor White
    Write-Host ""
    Write-Host "您可以手动打开此文件验证格式" -ForegroundColor Gray

} catch {
    Write-Host "❌ 查询失败: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
