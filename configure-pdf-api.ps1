# PDF API 配置脚本
# 帮助快速配置 PDF 生成服务

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "PDF API 配置向导" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 显示可用的服务选项
Write-Host "可用的 PDF API 服务:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. PDFShift (推荐)" -ForegroundColor Green
Write-Host "   - 官网: https://pdfshift.io/" -ForegroundColor Gray
Write-Host "   - 免费额度: 50 次/月" -ForegroundColor Gray
Write-Host "   - 付费: $17/月 (5,000 次)" -ForegroundColor Gray
Write-Host ""
Write-Host "2. API2PDF" -ForegroundColor Green
Write-Host "   - 官网: https://www.api2pdf.com/" -ForegroundColor Gray
Write-Host "   - 免费试用: 100 次" -ForegroundColor Gray
Write-Host "   - 付费: $9/月 (1,000 次)" -ForegroundColor Gray
Write-Host ""
Write-Host "3. PDFLayer" -ForegroundColor Green
Write-Host "   - 官网: https://pdflayer.com/" -ForegroundColor Gray
Write-Host "   - 免费额度: 100 次/月" -ForegroundColor Gray
Write-Host "   - 付费: $9.99/月 (1,000 次)" -ForegroundColor Gray
Write-Host ""
Write-Host "4. HTML2PDF Rocket" -ForegroundColor Green
Write-Host "   - 官网: https://html2pdfrocket.com/" -ForegroundColor Gray
Write-Host "   - 免费额度: 200 次/月" -ForegroundColor Gray
Write-Host "   - 付费: $9/月 (2,000 次)" -ForegroundColor Gray
Write-Host ""
Write-Host "0. 跳过配置（使用免费文本 PDF）" -ForegroundColor Yellow
Write-Host ""

# 获取用户选择
$choice = Read-Host "请选择服务 (0-4)"

if ($choice -eq "0") {
    Write-Host ""
    Write-Host "✓ 将使用免费的文本 PDF 方案" -ForegroundColor Green
    Write-Host ""
    Write-Host "现在可以直接部署:" -ForegroundColor Cyan
    Write-Host "  supabase functions deploy submit-assessment" -ForegroundColor White
    exit 0
}

# 根据选择显示说明
$serviceName = ""
$serviceUrl = ""
$codeTemplate = ""

switch ($choice) {
    "1" {
        $serviceName = "PDFShift"
        $serviceUrl = "https://pdfshift.io/"
        $codeTemplate = "pdfshift"
    }
    "2" {
        $serviceName = "API2PDF"
        $serviceUrl = "https://www.api2pdf.com/"
        $codeTemplate = "api2pdf"
    }
    "3" {
        $serviceName = "PDFLayer"
        $serviceUrl = "https://pdflayer.com/"
        $codeTemplate = "pdflayer"
    }
    "4" {
        $serviceName = "HTML2PDF Rocket"
        $serviceUrl = "https://html2pdfrocket.com/"
        $codeTemplate = "html2pdfrocket"
    }
    default {
        Write-Host "无效的选择" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "配置 $serviceName" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 步骤 1: 注册
Write-Host "步骤 1: 注册账号" -ForegroundColor Yellow
Write-Host "  1. 访问: $serviceUrl" -ForegroundColor Gray
Write-Host "  2. 点击 'Sign Up' 注册账号" -ForegroundColor Gray
Write-Host "  3. 验证邮箱并登录" -ForegroundColor Gray
Write-Host ""
$continue = Read-Host "完成注册后按 Enter 继续..."

# 步骤 2: 获取 API Key
Write-Host ""
Write-Host "步骤 2: 获取 API Key" -ForegroundColor Yellow
Write-Host "  1. 登录到 Dashboard" -ForegroundColor Gray
Write-Host "  2. 找到 'API Key' 或 'Settings' 页面" -ForegroundColor Gray
Write-Host "  3. 复制您的 API Key" -ForegroundColor Gray
Write-Host ""
$apiKey = Read-Host "请粘贴您的 API Key"

if ([string]::IsNullOrWhiteSpace($apiKey)) {
    Write-Host ""
    Write-Host "❌ API Key 不能为空" -ForegroundColor Red
    exit 1
}

# 步骤 3: 配置 Secret
Write-Host ""
Write-Host "步骤 3: 配置 Supabase Secret" -ForegroundColor Yellow
Write-Host "  执行命令..." -ForegroundColor Gray
Write-Host ""

try {
    $output = supabase secrets set PDF_API_KEY=$apiKey 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Secret 配置成功" -ForegroundColor Green
    } else {
        Write-Host "❌ Secret 配置失败: $output" -ForegroundColor Red
        Write-Host ""
        Write-Host "请手动执行:" -ForegroundColor Yellow
        Write-Host "  supabase secrets set PDF_API_KEY=$apiKey" -ForegroundColor White
        exit 1
    }
} catch {
    Write-Host "❌ 执行失败: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "请手动执行:" -ForegroundColor Yellow
    Write-Host "  supabase secrets set PDF_API_KEY=$apiKey" -ForegroundColor White
    exit 1
}

# 步骤 4: 更新代码
Write-Host ""
Write-Host "步骤 4: 更新代码" -ForegroundColor Yellow
Write-Host "  需要修改 pdf.ts 文件以支持 $serviceName" -ForegroundColor Gray
Write-Host ""
Write-Host "请查看文档了解如何修改:" -ForegroundColor Cyan
Write-Host "  PDF_API_配置指南.md" -ForegroundColor White
Write-Host ""
Write-Host "或者使用以下代码模板:" -ForegroundColor Cyan

# 显示代码模板
if ($codeTemplate -eq "pdfshift") {
    Write-Host @"

// 在 pdf.ts 中的 generatePDFFromHTML 函数中使用:

const response = await fetch("https://api.pdfshift.io/v3/convert/pdf", {
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    "Authorization": `Basic ${btoa(apiKey + ":")}`,
  },
  body: JSON.stringify({
    source: html,
    format: "A4",
    margin: "20mm",
  }),
});

"@ -ForegroundColor White
} elseif ($codeTemplate -eq "api2pdf") {
    Write-Host @"

// 在 pdf.ts 中的 generatePDFFromHTML 函数中使用:

const response = await fetch("https://v2.api2pdf.com/chrome/html", {
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    "Authorization": apiKey,
  },
  body: JSON.stringify({
    html: html,
    inlinePdf: true,
    fileName: "report.pdf",
  }),
});

"@ -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "配置完成!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "下一步:" -ForegroundColor Yellow
Write-Host "  1. 根据文档更新 pdf.ts 文件" -ForegroundColor White
Write-Host "  2. 部署 Edge Function:" -ForegroundColor White
Write-Host "     supabase functions deploy submit-assessment" -ForegroundColor Cyan
Write-Host "  3. 测试 PDF 生成:" -ForegroundColor White
Write-Host "     .\test-pdf-generation.ps1" -ForegroundColor Cyan
Write-Host ""
