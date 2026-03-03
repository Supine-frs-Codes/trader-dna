# Trader DNA 配置诊断脚本
# 检查所有配置是否正确

Write-Host "🔍 Trader DNA 配置诊断工具" -ForegroundColor Cyan
Write-Host ""

$issues = @()
$warnings = @()

# 检查 .env 文件
Write-Host "1. 检查 .env 文件..." -ForegroundColor Yellow
if (Test-Path ".env") {
    Write-Host "   ✓ .env 文件存在" -ForegroundColor Green
    
    $envContent = Get-Content .env
    
    # 检查 Supabase URL
    $supabaseUrl = ($envContent | Select-String "^SUPABASE_URL=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })
    if ($supabaseUrl -and $supabaseUrl -match "https://.*\.supabase\.co") {
        Write-Host "   ✓ SUPABASE_URL 已配置" -ForegroundColor Green
    } else {
        Write-Host "   ✗ SUPABASE_URL 未配置或格式错误" -ForegroundColor Red
        $issues += "SUPABASE_URL 未正确配置"
    }
    
    # 检查 Anon Key
    $anonKey = ($envContent | Select-String "^SUPABASE_ANON_KEY=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })
    if ($anonKey -and $anonKey.Length -gt 100) {
        Write-Host "   ✓ SUPABASE_ANON_KEY 已配置" -ForegroundColor Green
    } else {
        Write-Host "   ✗ SUPABASE_ANON_KEY 未配置" -ForegroundColor Red
        $issues += "SUPABASE_ANON_KEY 未配置"
    }
    
    # 检查 Service Role Key
    $serviceKey = ($envContent | Select-String "^SUPABASE_SERVICE_ROLE_KEY=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })
    if ($serviceKey -and $serviceKey.Length -gt 100) {
        Write-Host "   ✓ SUPABASE_SERVICE_ROLE_KEY 已配置" -ForegroundColor Green
    } else {
        Write-Host "   ✗ SUPABASE_SERVICE_ROLE_KEY 未配置" -ForegroundColor Red
        $issues += "SUPABASE_SERVICE_ROLE_KEY 未配置"
    }
    
    # 检查企业微信
    $wecomUrl = ($envContent | Select-String "^WECOM_WEBHOOK_URL=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })
    if ($wecomUrl -and $wecomUrl -match "qyapi\.weixin\.qq\.com") {
        Write-Host "   ✓ WECOM_WEBHOOK_URL 已配置" -ForegroundColor Green
    } else {
        Write-Host "   ⚠ WECOM_WEBHOOK_URL 未配置（可选）" -ForegroundColor Yellow
        $warnings += "企业微信 Webhook 未配置"
    }
    
} else {
    Write-Host "   ✗ .env 文件不存在" -ForegroundColor Red
    $issues += ".env 文件不存在"
}

Write-Host ""

# 检查后端依赖
Write-Host "2. 检查后端依赖..." -ForegroundColor Yellow
if (Test-Path "supabase/node_modules") {
    Write-Host "   ✓ 后端依赖已安装" -ForegroundColor Green
} else {
    Write-Host "   ✗ 后端依赖未安装" -ForegroundColor Red
    $issues += "后端依赖未安装"
}

Write-Host ""

# 检查 Supabase CLI
Write-Host "3. 检查 Supabase CLI..." -ForegroundColor Yellow
if (Get-Command supabase -ErrorAction SilentlyContinue) {
    $version = supabase --version
    Write-Host "   ✓ Supabase CLI 已安装: $version" -ForegroundColor Green
} else {
    Write-Host "   ✗ Supabase CLI 未安装" -ForegroundColor Red
    $issues += "Supabase CLI 未安装（部署 Edge Function 需要）"
}

Write-Host ""

# 检查数据库连接
Write-Host "4. 检查数据库连接..." -ForegroundColor Yellow
if ($supabaseUrl -and $anonKey) {
    try {
        $testUrl = "$supabaseUrl/rest/v1/"
        $headers = @{
            "apikey" = $anonKey
            "Authorization" = "Bearer $anonKey"
        }
        $response = Invoke-WebRequest -Uri $testUrl -Headers $headers -Method GET -UseBasicParsing -TimeoutSec 5
        Write-Host "   ✓ 可以连接到 Supabase" -ForegroundColor Green
    } catch {
        Write-Host "   ✗ 无法连接到 Supabase" -ForegroundColor Red
        $issues += "无法连接到 Supabase（检查 URL 和密钥）"
    }
} else {
    Write-Host "   ⊘ 跳过（Supabase 未配置）" -ForegroundColor Gray
}

Write-Host ""

# 检查 Edge Function
Write-Host "5. 检查 Edge Function..." -ForegroundColor Yellow
if ($supabaseUrl -and $anonKey) {
    try {
        $functionUrl = "$supabaseUrl/functions/v1/submit-assessment"
        $headers = @{
            "Content-Type" = "application/json"
            "Authorization" = "Bearer $anonKey"
        }
        # 发送 OPTIONS 请求检查 CORS
        $response = Invoke-WebRequest -Uri $functionUrl -Method OPTIONS -Headers $headers -UseBasicParsing -TimeoutSec 5
        Write-Host "   ✓ Edge Function 已部署" -ForegroundColor Green
    } catch {
        if ($_.Exception.Message -match "404") {
            Write-Host "   ✗ Edge Function 未部署" -ForegroundColor Red
            $issues += "Edge Function 未部署到 Supabase"
        } else {
            Write-Host "   ⚠ 无法确认 Edge Function 状态" -ForegroundColor Yellow
            $warnings += "Edge Function 状态未知"
        }
    }
} else {
    Write-Host "   ⊘ 跳过（Supabase 未配置）" -ForegroundColor Gray
}

Write-Host ""

# 总结
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "诊断总结" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($issues.Count -eq 0 -and $warnings.Count -eq 0) {
    Write-Host "✅ 所有配置正常！" -ForegroundColor Green
    Write-Host ""
    Write-Host "你可以开始测试了：" -ForegroundColor White
    Write-Host "  .\test-backend.ps1" -ForegroundColor Gray
} else {
    if ($issues.Count -gt 0) {
        Write-Host "❌ 发现 $($issues.Count) 个问题：" -ForegroundColor Red
        Write-Host ""
        foreach ($issue in $issues) {
            Write-Host "  • $issue" -ForegroundColor Red
        }
        Write-Host ""
    }
    
    if ($warnings.Count -gt 0) {
        Write-Host "⚠️ 发现 $($warnings.Count) 个警告：" -ForegroundColor Yellow
        Write-Host ""
        foreach ($warning in $warnings) {
            Write-Host "  • $warning" -ForegroundColor Yellow
        }
        Write-Host ""
    }
    
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "建议的修复步骤" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    if ($issues -contains ".env 文件不存在") {
        Write-Host "1. 创建 .env 文件" -ForegroundColor White
        Write-Host "   复制 .env.example 为 .env" -ForegroundColor Gray
        Write-Host ""
    }
    
    if ($issues -match "SUPABASE.*未配置") {
        Write-Host "2. 配置 Supabase 连接" -ForegroundColor White
        Write-Host "   运行: .\setup-backend.ps1" -ForegroundColor Gray
        Write-Host "   或查看: SUPABASE_KEYS_GUIDE.md" -ForegroundColor Gray
        Write-Host ""
    }
    
    if ($issues -contains "后端依赖未安装") {
        Write-Host "3. 安装后端依赖" -ForegroundColor White
        Write-Host "   cd supabase" -ForegroundColor Gray
        Write-Host "   npm install" -ForegroundColor Gray
        Write-Host ""
    }
    
    if ($issues -contains "Supabase CLI 未安装（部署 Edge Function 需要）") {
        Write-Host "4. 安装 Supabase CLI" -ForegroundColor White
        Write-Host "   scoop bucket add supabase https://github.com/supabase/scoop-bucket.git" -ForegroundColor Gray
        Write-Host "   scoop install supabase" -ForegroundColor Gray
        Write-Host ""
    }
    
    if ($issues -contains "Edge Function 未部署到 Supabase") {
        Write-Host "5. 部署 Edge Function" -ForegroundColor White
        Write-Host "   supabase login" -ForegroundColor Gray
        Write-Host "   supabase link --project-ref YOUR_PROJECT_ID" -ForegroundColor Gray
        Write-Host "   supabase functions deploy submit-assessment" -ForegroundColor Gray
        Write-Host "   或查看: EDGE_FUNCTION_DEPLOY_GUIDE.md" -ForegroundColor Gray
        Write-Host ""
    }
    
    if ($warnings -contains "企业微信 Webhook 未配置") {
        Write-Host "6. 配置企业微信（可选）" -ForegroundColor White
        Write-Host "   查看: WECOM_WEBHOOK_GUIDE.md" -ForegroundColor Gray
        Write-Host ""
    }
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "相关文档" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "• DEBUG_SUMMARY.md - 调试环境总结" -ForegroundColor Gray
Write-Host "• SUPABASE_KEYS_GUIDE.md - Supabase 密钥获取" -ForegroundColor Gray
Write-Host "• DATABASE_DEPLOY_GUIDE.md - 数据库部署" -ForegroundColor Gray
Write-Host "• EDGE_FUNCTION_DEPLOY_GUIDE.md - Edge Function 部署" -ForegroundColor Gray
Write-Host "• WECOM_WEBHOOK_GUIDE.md - 企业微信配置" -ForegroundColor Gray
Write-Host ""
