# 前端配置脚本
# 从 .env 文件读取配置并更新前端 config.js

Write-Host "🔧 配置前端连接到 Supabase" -ForegroundColor Cyan
Write-Host ""

# 检查 .env 文件
if (-not (Test-Path ".env")) {
    Write-Host "✗ 未找到 .env 文件" -ForegroundColor Red
    Write-Host "请先运行 .\setup-backend.ps1 配置后端" -ForegroundColor Yellow
    exit 1
}

# 读取配置
$envContent = Get-Content .env
$supabaseUrl = ($envContent | Select-String "^SUPABASE_URL=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })
$anonKey = ($envContent | Select-String "^SUPABASE_ANON_KEY=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })

# 验证配置
if (-not $supabaseUrl -or $supabaseUrl -eq "") {
    Write-Host "✗ SUPABASE_URL 未配置" -ForegroundColor Red
    exit 1
}

if (-not $anonKey -or $anonKey -eq "") {
    Write-Host "✗ SUPABASE_ANON_KEY 未配置" -ForegroundColor Red
    exit 1
}

Write-Host "✓ 已读取配置" -ForegroundColor Green
Write-Host "  Supabase URL: $supabaseUrl" -ForegroundColor Gray
Write-Host "  Anon Key: $($anonKey.Substring(0, 20))..." -ForegroundColor Gray
Write-Host ""

# 配置文件路径
$configPath = "交易员性格能力评估（Trader DNA）/Front/config.js"

if (-not (Test-Path $configPath)) {
    Write-Host "✗ 未找到前端配置文件: $configPath" -ForegroundColor Red
    exit 1
}

# 读取当前配置
$configContent = Get-Content $configPath -Raw

# 替换配置
$newConfig = $configContent `
    -replace "supabaseUrl: 'https://your-project\.supabase\.co'", "supabaseUrl: '$supabaseUrl'" `
    -replace "supabaseAnonKey: 'your-anon-key'", "supabaseAnonKey: '$anonKey'"

# 写入文件
$newConfig | Out-File -FilePath $configPath -Encoding UTF8 -NoNewline

Write-Host "✓ 前端配置已更新" -ForegroundColor Green
Write-Host ""

# 验证配置
Write-Host "验证配置..." -ForegroundColor Yellow
$verifyContent = Get-Content $configPath -Raw

if ($verifyContent -match $supabaseUrl -and $verifyContent -match $anonKey.Substring(0, 20)) {
    Write-Host "✓ 配置验证成功" -ForegroundColor Green
} else {
    Write-Host "⚠ 配置可能未正确写入，请手动检查" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "✅ 前端配置完成" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "下一步:" -ForegroundColor White
Write-Host "  1. 启动前端服务器:" -ForegroundColor Gray
Write-Host "     .\start-frontend.ps1" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. 在浏览器中访问:" -ForegroundColor Gray
Write-Host "     http://localhost:8080/assessment.html" -ForegroundColor Gray
Write-Host ""
Write-Host "  3. 完成一次测评，测试完整流程" -ForegroundColor Gray
Write-Host ""

Write-Host "注意事项:" -ForegroundColor Yellow
Write-Host "  • 前端使用的是 Anon Key（公开密钥），安全" -ForegroundColor Gray
Write-Host "  • 确保 Edge Function 已部署，否则提交会失败" -ForegroundColor Gray
Write-Host "  • 打开浏览器开发者工具（F12）查看日志" -ForegroundColor Gray
Write-Host ""
