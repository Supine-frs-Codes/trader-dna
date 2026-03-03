# 直接测试 PDFShift API
# 验证 API Key 是否有效

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "测试 PDFShift API" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$apiKey = "sk_4b202efae29c19700b2102000daaaca1bb065a57"

Write-Host "API Key: $apiKey" -ForegroundColor Yellow
Write-Host ""

# 简单的 HTML 测试
$html = @"
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Test PDF</title>
</head>
<body>
    <h1>测试 PDF 生成</h1>
    <p>这是一个测试文档，用于验证 PDFShift API 是否正常工作。</p>
    <p>中文字符测试：德湃交易 Deltapex Trading</p>
</body>
</html>
"@

Write-Host "准备测试 HTML..." -ForegroundColor Yellow
Write-Host "HTML 长度: $($html.Length) 字符" -ForegroundColor Gray
Write-Host ""

# Base64 编码 API Key（PDFShift 不需要 Base64，直接使用 X-API-Key header）
Write-Host "使用 X-API-Key header 进行认证" -ForegroundColor Gray
Write-Host ""

# 准备请求
$body = @{
    source = $html
    format = "A4"
    margin = "20mm"
} | ConvertTo-Json

Write-Host "发送请求到 PDFShift API..." -ForegroundColor Yellow

try {
    $response = Invoke-WebRequest -Uri "https://api.pdfshift.io/v3/convert/pdf" `
        -Method POST `
        -Headers @{
            "Content-Type" = "application/json"
            "X-API-Key" = $apiKey
        } `
        -Body $body `
        -UseBasicParsing

    Write-Host ""
    Write-Host "✅ API 调用成功!" -ForegroundColor Green
    Write-Host ""
    Write-Host "响应状态: $($response.StatusCode)" -ForegroundColor Green
    Write-Host "内容类型: $($response.Headers['Content-Type'])" -ForegroundColor Gray
    Write-Host "内容长度: $($response.Content.Length) bytes" -ForegroundColor Gray
    Write-Host ""

    # 检查是否为 PDF
    $pdfHeader = [System.Text.Encoding]::ASCII.GetString($response.Content[0..3])
    
    if ($pdfHeader -eq "%PDF") {
        Write-Host "✅ 返回的是真实 PDF 文件!" -ForegroundColor Green
        Write-Host ""
        Write-Host "PDF 特征:" -ForegroundColor Cyan
        Write-Host "  - 文件头: %PDF" -ForegroundColor White
        Write-Host "  - 文件大小: $($response.Content.Length) bytes" -ForegroundColor White
        Write-Host ""
        
        # 保存 PDF
        $tempFile = [System.IO.Path]::GetTempFileName() + ".pdf"
        [System.IO.File]::WriteAllBytes($tempFile, $response.Content)
        
        Write-Host "✅ PDF 已保存到:" -ForegroundColor Green
        Write-Host "   $tempFile" -ForegroundColor White
        Write-Host ""
        Write-Host "您可以打开此文件验证 PDF 内容" -ForegroundColor Gray
    } else {
        Write-Host "⚠️  返回的不是 PDF 文件" -ForegroundColor Yellow
        Write-Host "文件头: $pdfHeader" -ForegroundColor Gray
    }

} catch {
    Write-Host ""
    Write-Host "❌ API 调用失败!" -ForegroundColor Red
    Write-Host ""
    Write-Host "错误信息:" -ForegroundColor Yellow
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    
    if ($_.Exception.Response) {
        $statusCode = $_.Exception.Response.StatusCode.value__
        Write-Host "HTTP 状态码: $statusCode" -ForegroundColor Red
        
        try {
            $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
            $responseBody = $reader.ReadToEnd()
            Write-Host "响应内容:" -ForegroundColor Yellow
            Write-Host $responseBody -ForegroundColor Red
        } catch {
            Write-Host "无法读取响应内容" -ForegroundColor Gray
        }
    }
    
    Write-Host ""
    Write-Host "可能的原因:" -ForegroundColor Yellow
    Write-Host "  1. API Key 无效或已过期" -ForegroundColor Gray
    Write-Host "  2. 网络连接问题" -ForegroundColor Gray
    Write-Host "  3. PDFShift 服务暂时不可用" -ForegroundColor Gray
    Write-Host ""
    Write-Host "建议:" -ForegroundColor Cyan
    Write-Host "  1. 登录 PDFShift Dashboard 验证 API Key" -ForegroundColor White
    Write-Host "  2. 检查账号状态和使用量" -ForegroundColor White
    Write-Host "  3. 尝试重新生成 API Key" -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
