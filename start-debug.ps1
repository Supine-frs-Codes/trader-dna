# Trader DNA 本地调试启动脚本
# 使用方法: .\start-debug.ps1

Write-Host "🚀 Trader DNA 本地调试环境启动中..." -ForegroundColor Cyan
Write-Host ""

# 检查 Node.js
Write-Host "📦 检查 Node.js..." -ForegroundColor Yellow
if (Get-Command node -ErrorAction SilentlyContinue) {
    $nodeVersion = node --version
    Write-Host "✓ Node.js 已安装: $nodeVersion" -ForegroundColor Green
} else {
    Write-Host "✗ Node.js 未安装，请先安装 Node.js" -ForegroundColor Red
    exit 1
}

# 检查 Supabase CLI
Write-Host "📦 检查 Supabase CLI..." -ForegroundColor Yellow
if (Get-Command supabase -ErrorAction SilentlyContinue) {
    $supabaseVersion = supabase --version
    Write-Host "✓ Supabase CLI 已安装: $supabaseVersion" -ForegroundColor Green
} else {
    Write-Host "⚠ Supabase CLI 未安装" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Supabase CLI 需要使用官方安装方式，请选择一种方法安装：" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "方法 1 - 使用 Scoop (推荐):" -ForegroundColor White
    Write-Host "  scoop bucket add supabase https://github.com/supabase/scoop-bucket.git" -ForegroundColor Gray
    Write-Host "  scoop install supabase" -ForegroundColor Gray
    Write-Host ""
    Write-Host "方法 2 - 使用 Chocolatey:" -ForegroundColor White
    Write-Host "  choco install supabase" -ForegroundColor Gray
    Write-Host ""
    Write-Host "方法 3 - 手动下载:" -ForegroundColor White
    Write-Host "  访问 https://github.com/supabase/cli/releases" -ForegroundColor Gray
    Write-Host ""
    Write-Host "注意: 本地调试不是必须的，你可以直接使用远程 Supabase 进行前端调试" -ForegroundColor Yellow
    Write-Host ""
}

# 检查后端依赖
Write-Host ""
Write-Host "📦 检查后端依赖..." -ForegroundColor Yellow
if (Test-Path "supabase/node_modules") {
    Write-Host "✓ 后端依赖已安装" -ForegroundColor Green
} else {
    Write-Host "正在安装后端依赖..." -ForegroundColor Yellow
    Set-Location supabase
    npm install
    Set-Location ..
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ 依赖安装失败" -ForegroundColor Red
        exit 1
    }
}

# 运行测试
Write-Host ""
Write-Host "🧪 运行后端测试..." -ForegroundColor Yellow
Set-Location supabase
npm test
Set-Location ..
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠ 部分测试失败，但继续启动..." -ForegroundColor Yellow
} else {
    Write-Host "✓ 所有测试通过" -ForegroundColor Green
}

# 提示用户选择调试模式
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "请选择调试模式:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "1. 启动前端调试服务器 (推荐)" -ForegroundColor White
Write-Host "2. 启动本地 Supabase (需要 Docker)" -ForegroundColor White
Write-Host "3. 仅查看配置信息" -ForegroundColor White
Write-Host "4. 退出" -ForegroundColor White
Write-Host ""

$choice = Read-Host "请输入选项 (1-4)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "🌐 启动前端调试服务器..." -ForegroundColor Cyan
        Write-Host ""
        Write-Host "前端将运行在: http://localhost:8080" -ForegroundColor Green
        Write-Host "按 Ctrl+C 停止服务器" -ForegroundColor Yellow
        Write-Host ""
        npx http-server "交易员性格能力评估（Trader DNA）/Front" -p 8080 -o
    }
    "2" {
        Write-Host ""
        Write-Host "🐳 启动本地 Supabase..." -ForegroundColor Cyan
        Write-Host ""
        
        if (-not (Get-Command supabase -ErrorAction SilentlyContinue)) {
            Write-Host "✗ Supabase CLI 未安装" -ForegroundColor Red
            Write-Host ""
            Write-Host "请先安装 Supabase CLI，推荐使用 Scoop:" -ForegroundColor Yellow
            Write-Host "  scoop bucket add supabase https://github.com/supabase/scoop-bucket.git" -ForegroundColor White
            Write-Host "  scoop install supabase" -ForegroundColor White
            Write-Host ""
            Write-Host "或访问: https://github.com/supabase/cli#install-the-cli" -ForegroundColor Cyan
            exit 1
        }
        
        Write-Host "注意: 需要 Docker Desktop 运行" -ForegroundColor Yellow
        Write-Host ""
        supabase start
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "✓ Supabase 已启动" -ForegroundColor Green
            Write-Host ""
            Write-Host "Supabase Studio: http://localhost:54323" -ForegroundColor Cyan
            Write-Host "API URL: http://localhost:54321" -ForegroundColor Cyan
            Write-Host ""
            Write-Host "运行以下命令查看状态:" -ForegroundColor Yellow
            Write-Host "  supabase status" -ForegroundColor White
            Write-Host ""
            Write-Host "运行以下命令停止:" -ForegroundColor Yellow
            Write-Host "  supabase stop" -ForegroundColor White
        } else {
            Write-Host "✗ Supabase 启动失败，请确保 Docker Desktop 正在运行" -ForegroundColor Red
        }
    }
    "3" {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "📋 配置信息" -ForegroundColor Cyan
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host ""
        
        if (Test-Path ".env") {
            Write-Host "✓ .env 文件存在" -ForegroundColor Green
            Write-Host ""
            Write-Host "当前配置:" -ForegroundColor Yellow
            Get-Content .env | Select-String -Pattern "^[^#]" | ForEach-Object {
                if ($_ -match "=(.+)") {
                    $value = $matches[1]
                    if ($value -and $value -ne "") {
                        Write-Host "  $_" -ForegroundColor White
                    }
                }
            }
        } else {
            Write-Host "⚠ .env 文件不存在" -ForegroundColor Yellow
            Write-Host "请复制 .env.example 为 .env 并填入配置" -ForegroundColor Yellow
        }
        
        Write-Host ""
        Write-Host "前端配置文件:" -ForegroundColor Yellow
        Write-Host "  交易员性格能力评估（Trader DNA）/Front/config.js" -ForegroundColor White
        Write-Host ""
        Write-Host "详细调试指南请查看: LOCAL_DEBUG.md" -ForegroundColor Cyan
    }
    "4" {
        Write-Host "👋 再见！" -ForegroundColor Cyan
        exit 0
    }
    default {
        Write-Host "无效选项" -ForegroundColor Red
        exit 1
    }
}
