# 启动本地前端测试服务器
# 使用 Python 内置的 HTTP 服务器

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  德湃交易员 DNA 测评系统 - 前端测试" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$frontendPath = "交易员性格能力评估（Trader DNA）\Front"

if (-not (Test-Path $frontendPath)) {
    Write-Host "✗ 错误: 找不到前端目录" -ForegroundColor Red
    Write-Host "  路径: $frontendPath" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ 前端目录已找到" -ForegroundColor Green
Write-Host ""

# 检查 Python 是否安装
$pythonCmd = $null
if (Get-Command python -ErrorAction SilentlyContinue) {
    $pythonCmd = "python"
} elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
    $pythonCmd = "python3"
} else {
    Write-Host "✗ 错误: 未找到 Python" -ForegroundColor Red
    Write-Host "  请安装 Python 3.x: https://www.python.org/downloads/" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "或者使用其他方式启动前端:" -ForegroundColor Yellow
    Write-Host "  1. 使用 VS Code Live Server 扩展" -ForegroundColor Cyan
    Write-Host "  2. 使用 Node.js: npx http-server '$frontendPath' -p 8000" -ForegroundColor Cyan
    exit 1
}

Write-Host "✓ Python 已安装: $pythonCmd" -ForegroundColor Green
Write-Host ""

Write-Host "启动本地服务器..." -ForegroundColor Cyan
Write-Host "  地址: http://localhost:8000" -ForegroundColor Green
Write-Host "  目录: $frontendPath" -ForegroundColor Gray
Write-Host ""
Write-Host "访问以下页面开始测试:" -ForegroundColor Yellow
Write-Host "  个人信息页: http://localhost:8000/personal-info.html" -ForegroundColor Cyan
Write-Host "  评估页面:   http://localhost:8000/assessment.html" -ForegroundColor Cyan
Write-Host "  结果页面:   http://localhost:8000/result.html" -ForegroundColor Cyan
Write-Host ""
Write-Host "按 Ctrl+C 停止服务器" -ForegroundColor Yellow
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 切换到前端目录并启动服务器
Set-Location $frontendPath
& $pythonCmd -m http.server 8000
