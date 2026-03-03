# 企业微信 Webhook 完整测试脚本
# 自动测试所有消息类型

Write-Host "🧪 企业微信 Webhook 完整测试" -ForegroundColor Cyan
Write-Host ""

# 检查 .env 文件
if (-not (Test-Path ".env")) {
    Write-Host "✗ 未找到 .env 文件" -ForegroundColor Red
    exit 1
}

# 读取 webhook URL
$envContent = Get-Content .env
$webhookUrl = ($envContent | Select-String "^WECOM_WEBHOOK_URL=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })

if (-not $webhookUrl -or $webhookUrl -eq "") {
    Write-Host "✗ WECOM_WEBHOOK_URL 未配置" -ForegroundColor Red
    exit 1
}

Write-Host "✓ 已读取 Webhook URL" -ForegroundColor Green
Write-Host ""

# 测试函数
function Test-WeComMessage {
    param(
        [string]$TestName,
        [hashtable]$Message
    )
    
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    Write-Host "测试: $TestName" -ForegroundColor White
    Write-Host ""
    
    try {
        $jsonBody = $Message | ConvertTo-Json -Depth 10
        $response = Invoke-WebRequest -Uri $webhookUrl -Method POST -Body $jsonBody -ContentType "application/json" -UseBasicParsing
        $result = $response.Content | ConvertFrom-Json
        
        if ($result.errcode -eq 0) {
            Write-Host "✓ 发送成功" -ForegroundColor Green
            return $true
        } else {
            Write-Host "✗ 发送失败: $($result.errmsg)" -ForegroundColor Red
            return $false
        }
    } catch {
        Write-Host "✗ 请求失败: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

# 测试 1: 简单文本
$message1 = @{
    msgtype = "text"
    text = @{
        content = "✅ 测试 1/4: 简单文本消息`n`n发送时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    }
}
$result1 = Test-WeComMessage -TestName "简单文本消息" -Message $message1
Start-Sleep -Seconds 2

# 测试 2: Markdown 格式
$message2 = @{
    msgtype = "markdown"
    markdown = @{
        content = @"
# ✅ 测试 2/4: Markdown 格式

## 配置状态
> <font color="info">企业微信集成配置成功</font>

**测试项目**:
- Webhook URL: 已配置
- 消息格式: Markdown
- 发送状态: 正常

**测试时间**: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
"@
    }
}
$result2 = Test-WeComMessage -TestName "Markdown 格式消息" -Message $message2
Start-Sleep -Seconds 2

# 测试 3: 测评通知（模拟）
$message3 = @{
    msgtype = "markdown"
    markdown = @{
        content = @"
📊 **测试 3/4: 测评通知（模拟）**

**微信号**: test_user_$(Get-Date -Format 'HHmmss')
**画像类型**: 无情交易机器
**核心痛点**: 资金规模限制策略发挥
**报告ID**: RPT-TEST-$(Get-Date -Format 'yyyyMMddHHmmss')

**五维得分**:
> R(风险耐受): 85 | E(执行力): 90 | L(逻辑深度): 60
> F(专注力): 50 | A(心态韧性): 70

**首攻话术建议**:
> 【首攻话术】您好！看到您的测评结果，执行力和风控都是顶级水平，这种DNA不操作大资金是行业的损失。

---
⏰ 测试时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
"@
    }
}
$result3 = Test-WeComMessage -TestName "测评通知（模拟）" -Message $message3
Start-Sleep -Seconds 2

# 测试 4: 紧急预警通知（模拟）
$message4 = @{
    msgtype = "markdown"
    markdown = @{
        content = @"
⚠️ **测试 4/4: 紧急预警通知（模拟）**

> <font color="warning">⚠️ 爆仓高危画像，请立即跟进！</font>

**微信号**: test_gunner_$(Get-Date -Format 'HHmmss')
**画像类型**: 多巴胺枪手
**核心痛点**: 爆仓高危，情绪失控
**报告ID**: RPT-URGENT-$(Get-Date -Format 'yyyyMMddHHmmss')

**五维得分**:
> R(风险耐受): 20 | E(执行力): 40 | L(逻辑深度): 30
> F(专注力): 25 | A(心态韧性): 30

**首攻话术建议**:
> ⚠️ 紧急！您的测评触发了我们的爆仓预警系统。

---
⏰ 测试时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
"@
    }
}
$result4 = Test-WeComMessage -TestName "紧急预警通知（模拟）" -Message $message4

# 总结
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "测试总结" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$successCount = 0
if ($result1) { $successCount++ }
if ($result2) { $successCount++ }
if ($result3) { $successCount++ }
if ($result4) { $successCount++ }

Write-Host "测试结果: $successCount/4 通过" -ForegroundColor $(if ($successCount -eq 4) { "Green" } else { "Yellow" })
Write-Host ""

if ($successCount -eq 4) {
    Write-Host "✅ 所有测试通过！企业微信集成配置完全正确！" -ForegroundColor Green
    Write-Host ""
    Write-Host "请检查企业微信群聊，应该收到 4 条测试消息：" -ForegroundColor White
    Write-Host "  1. 简单文本消息" -ForegroundColor Gray
    Write-Host "  2. Markdown 格式消息" -ForegroundColor Gray
    Write-Host "  3. 测评通知（模拟）" -ForegroundColor Gray
    Write-Host "  4. 紧急预警通知（模拟）" -ForegroundColor Gray
} else {
    Write-Host "⚠️ 部分测试失败，请检查配置" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "下一步: 运行 .\test-backend.ps1 测试完整的后端集成" -ForegroundColor Cyan
Write-Host ""
