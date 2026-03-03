# Trader DNA 前端调试快速启动
# 使用方法: .\start-frontend.ps1

Write-Host "🚀 启动 Trader DNA 前端调试服务器..." -ForegroundColor Cyan
Write-Host ""

# 检查 Node.js
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host "✗ Node.js 未安装，请先安装 Node.js: https://nodejs.org/" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Node.js 已安装: $(node --version)" -ForegroundColor Green
Write-Host ""

# 显示配置提示
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "📋 配置检查" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$configPath = "交易员性格能力评估（Trader DNA）/Front/config.js"
$configContent = Get-Content $configPath -Raw

if ($configContent -match "your-project\.supabase\.co") {
    Write-Host "⚠ 前端配置尚未更新" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "请编辑以下文件配置 Supabase 连接:" -ForegroundColor White
    Write-Host "  $configPath" -ForegroundColor Gray
    Write-Host ""
    Write-Host "需要填入:" -ForegroundColor White
    Write-Host "  - supabaseUrl: 你的 Supabase 项目 URL" -ForegroundColor Gray
    Write-Host "  - supabaseAnonKey: 你的 Supabase 匿名密钥" -ForegroundColor Gray
    Write-Host ""
    Write-Host "提示: 如果只是查看前端界面，可以暂时不配置" -ForegroundColor Cyan
    Write-Host ""
} else {
    Write-Host "✓ 前端配置已更新" -ForegroundColor Green
    Write-Host ""
}

# 询问是否继续
$continue = Read-Host "是否继续启动前端服务器? (Y/n)"
if ($continue -eq "n" -or $continue -eq "N") {
    Write-Host "已取消" -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "🌐 启动前端服务器" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "前端将运行在: http://localhost:8080" -ForegroundColor Green
Write-Host ""
Write-Host "可访问的页面:" -ForegroundColor White
Write-Host "  - http://localhost:8080/assessment.html (测评问卷)" -ForegroundColor Gray
Write-Host "  - http://localhost:8080/result.html (结果展示)" -ForegroundColor Gray
Write-Host "  - http://localhost:8080/sample.html (示例页面)" -ForegroundColor Gray
Write-Host ""
Write-Host "按 Ctrl+C 停止服务器" -ForegroundColor Yellow
Write-Host ""
Write-Host "----------------------------------------" -ForegroundColor Cyan

# 启动服务器
npx http-server "交易员性格能力评估（Trader DNA）/Front" -p 8080 -o
