# Trader DNA 后端配置向导
# 使用方法: .\setup-backend.ps1

Write-Host "🔧 Trader DNA 后端配置向导" -ForegroundColor Cyan
Write-Host ""

Write-Host "本向导将帮助你配置后端测试所需的环境变量" -ForegroundColor White
Write-Host ""

# 检查是否已有配置
$envPath = ".env"
$hasConfig = $false

if (Test-Path $envPath) {
    $envContent = Get-Content $envPath -Raw
    if ($envContent -match "SUPABASE_URL=https://[a-z0-9]+\.supabase\.co") {
        $hasConfig = $true
        Write-Host "⚠ 检测到已有配置" -ForegroundColor Yellow
        $overwrite = Read-Host "是否重新配置? (y/N)"
        if ($overwrite -ne "y" -and $overwrite -ne "Y") {
            Write-Host "已取消" -ForegroundColor Yellow
            exit 0
        }
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "步骤 1: Supabase 项目配置" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "请访问 Supabase Dashboard 获取配置信息:" -ForegroundColor White
Write-Host "  1. 登录 https://app.supabase.com" -ForegroundColor Gray
Write-Host "  2. 选择你的项目" -ForegroundColor Gray
Write-Host "  3. 进入 Settings > API" -ForegroundColor Gray
Write-Host ""

# 获取 Project Reference ID
Write-Host "请输入 Project Reference ID (例如: vabcdefghijklm):" -ForegroundColor Yellow
$projectId = Read-Host "Project ID"

if (-not $projectId -or $projectId -eq "") {
    Write-Host "✗ Project ID 不能为空" -ForegroundColor Red
    exit 1
}

# 构建 URL
$supabaseUrl = "https://$projectId.supabase.co"

Write-Host ""
Write-Host "请输入 Supabase Anon Key (公开密钥):" -ForegroundColor Yellow
$anonKey = Read-Host "Anon Key"

if (-not $anonKey -or $anonKey -eq "") {
    Write-Host "✗ Anon Key 不能为空" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "请输入 Supabase Service Role Key (服务端密钥):" -ForegroundColor Yellow
$serviceKey = Read-Host "Service Role Key"

if (-not $serviceKey -or $serviceKey -eq "") {
    Write-Host "✗ Service Role Key 不能为空" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "步骤 2: 第三方集成配置 (可选)" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "是否配置飞书集成? (y/N):" -ForegroundColor Yellow
$configFeishu = Read-Host

$feishuAppId = ""
$feishuAppSecret = ""
$feishuBitableId = ""
$feishuTableId = ""

if ($configFeishu -eq "y" -or $configFeishu -eq "Y") {
    Write-Host ""
    Write-Host "飞书 App ID:" -ForegroundColor Yellow
    $feishuAppId = Read-Host
    
    Write-Host "飞书 App Secret:" -ForegroundColor Yellow
    $feishuAppSecret = Read-Host
    
    Write-Host "飞书 Bitable ID (App Token):" -ForegroundColor Yellow
    $feishuBitableId = Read-Host
    
    Write-Host "飞书 Table ID:" -ForegroundColor Yellow
    $feishuTableId = Read-Host
}

Write-Host ""
Write-Host "是否配置企业微信集成? (y/N):" -ForegroundColor Yellow
$configWecom = Read-Host

$wecomWebhook = ""

if ($configWecom -eq "y" -or $configWecom -eq "Y") {
    Write-Host ""
    Write-Host "企业微信 Webhook URL:" -ForegroundColor Yellow
    $wecomWebhook = Read-Host
}

# 生成 .env 文件内容
$envContent = @"
# ============================================
# Trader DNA 测评系统 - 部署环境变量配置
# ============================================
# 由配置向导自动生成: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

# --- 1. Supabase 项目配置 ---
# 项目 Reference ID
SUPABASE_PROJECT_ID=$projectId

# Supabase 项目 URL
SUPABASE_URL=$supabaseUrl

# Supabase 匿名密钥 (anon public key)
SUPABASE_ANON_KEY=$anonKey

# Supabase Service Role 密钥 (service_role secret)
SUPABASE_SERVICE_ROLE_KEY=$serviceKey

# --- 2. 飞书集成配置 (可选，如不需要可留空) ---
# 飞书开放平台 App ID
FEISHU_APP_ID=$feishuAppId

# 飞书开放平台 App Secret
FEISHU_APP_SECRET=$feishuAppSecret

# 飞书多维表格 App Token (bitable app token)
FEISHU_BITABLE_ID=$feishuBitableId

# 飞书多维表格 Table ID
FEISHU_TABLE_ID=$feishuTableId

# --- 3. 企业微信集成配置 (可选) ---
# 群机器人 Webhook URL
WECOM_WEBHOOK_URL=$wecomWebhook

"@

# 写入文件
$envContent | Out-File -FilePath $envPath -Encoding UTF8 -NoNewline

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "✓ 配置完成" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "配置已保存到: $envPath" -ForegroundColor White
Write-Host ""

Write-Host "配置摘要:" -ForegroundColor Yellow
Write-Host "  Supabase URL: $supabaseUrl" -ForegroundColor Gray
Write-Host "  Anon Key: $($anonKey.Substring(0, [Math]::Min(20, $anonKey.Length)))..." -ForegroundColor Gray
if ($feishuAppId) {
    Write-Host "  飞书集成: 已配置" -ForegroundColor Gray
} else {
    Write-Host "  飞书集成: 未配置" -ForegroundColor Gray
}
if ($wecomWebhook) {
    Write-Host "  企业微信集成: 已配置" -ForegroundColor Gray
} else {
    Write-Host "  企业微信集成: 未配置" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "下一步" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "1. 确保数据库表已创建:" -ForegroundColor White
Write-Host "   在 Supabase Dashboard > SQL Editor 中执行:" -ForegroundColor Gray
Write-Host "   supabase/migrations/001_create_assessments_table.sql" -ForegroundColor Gray
Write-Host ""

Write-Host "2. 确保 Edge Function 已部署:" -ForegroundColor White
Write-Host "   supabase functions deploy submit-assessment" -ForegroundColor Gray
Write-Host ""

Write-Host "3. 运行后端测试:" -ForegroundColor White
Write-Host "   .\test-backend.ps1" -ForegroundColor Gray
Write-Host ""

Write-Host "提示: 如果只测试 API 功能，不需要配置飞书和企业微信" -ForegroundColor Cyan
Write-Host ""
