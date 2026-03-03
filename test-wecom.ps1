# 企业微信 Webhook 测试脚本
# 使用方法: .\test-wecom.ps1

Write-Host "🧪 企业微信 Webhook 测试工具" -ForegroundColor Cyan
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
    Write-Host ""
    Write-Host "请在 .env 文件中配置 WECOM_WEBHOOK_URL" -ForegroundColor Yellow
    Write-Host "格式: WECOM_WEBHOOK_URL=https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=YOUR_KEY" -ForegroundColor Gray
    exit 1
}

Write-Host "✓ 已读取 Webhook URL" -ForegroundColor Green
Write-Host "  URL: $($webhookUrl.Substring(0, [Math]::Min(60, $webhookUrl.Length)))..." -ForegroundColor Gray
Write-Host ""

# 测试菜单
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "选择测试类型:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. 发送简单文本消息" -ForegroundColor White
Write-Host "2. 发送 Markdown 格式消息" -ForegroundColor White
Write-Host "3. 发送 Trader DNA 测评通知（模拟）" -ForegroundColor White
Write-Host "4. 发送紧急预警通知（模拟）" -ForegroundColor White
Write-Host "0. 退出" -ForegroundColor White
Write-Host ""

$choice = Read-Host "请输入选项 (0-4)"

if ($choice -eq "0") {
    Write-Host "👋 再见！" -ForegroundColor Cyan
    exit 0
}

# 构建测试消息
$message = $null

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "📤 发送简单文本消息..." -ForegroundColor Cyan
        $message = @{
            msgtype = "text"
            text = @{
                content = "✅ 测试消息：Trader DNA 企业微信集成配置成功！`n`n发送时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
            }
        }
    }
    "2" {
        Write-Host ""
        Write-Host "📤 发送 Markdown 格式消息..." -ForegroundColor Cyan
        $message = @{
            msgtype = "markdown"
            markdown = @{
                content = @"
# ✅ Trader DNA 测试通知

## 配置状态
> <font color="info">企业微信集成配置成功</font>

**测试项目**:
- Webhook URL: 已配置
- 消息格式: Markdown
- 发送状态: 正常

**测试时间**: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

---
如果您看到此消息，说明配置正确！
"@
            }
        }
    }
    "3" {
        Write-Host ""
        Write-Host "📤 发送测评通知（模拟）..." -ForegroundColor Cyan
        $message = @{
            msgtype = "markdown"
            markdown = @{
                content = @"
📊 **新测评完成通知**

**微信号**: test_user_$(Get-Date -Format 'HHmmss')
**画像类型**: 无情交易机器
**核心痛点**: 资金规模限制策略发挥
**报告ID**: RPT-TEST-$(Get-Date -Format 'yyyyMMddHHmmss')

**五维得分**:
> R(风险耐受): 85 | E(执行力): 90 | L(逻辑深度): 60
> F(专注力): 50 | A(心态韧性): 70

**首攻话术建议**:
> 【首攻话术】您好！看到您的测评结果，执行力和风控都是顶级水平，这种DNA不操作大资金是行业的损失。德湃正在招募这样的选手，有兴趣了解实盘考试吗？

---
⏰ 测试时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
"@
            }
        }
    }
    "4" {
        Write-Host ""
        Write-Host "📤 发送紧急预警通知（模拟）..." -ForegroundColor Cyan
        $message = @{
            msgtype = "markdown"
            markdown = @{
                content = @"
⚠️ **紧急预警 - 新测评完成**

> <font color="warning">⚠️ 爆仓高危画像，请立即跟进！</font>

**微信号**: test_gunner_$(Get-Date -Format 'HHmmss')
**画像类型**: 多巴胺枪手
**核心痛点**: 爆仓高危，情绪失控
**报告ID**: RPT-URGENT-$(Get-Date -Format 'yyyyMMddHHmmss')

**五维得分**:
> R(风险耐受): 20 | E(执行力): 40 | L(逻辑深度): 30
> F(专注力): 25 | A(心态韧性): 30

**首攻话术建议**:
> ⚠️ 紧急！您的测评触发了我们的爆仓预警系统。78%同类画像在6个月内清零，但还有机会！我这边有一份《强制止损手册》，能帮您踩住刹车，现在发给您？

---
⏰ 测试时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
"@
            }
        }
    }
    default {
        Write-Host "✗ 无效选项" -ForegroundColor Red
        exit 1
    }
}

# 发送消息
Write-Host ""
Write-Host "发送中..." -ForegroundColor Yellow

try {
    $jsonBody = $message | ConvertTo-Json -Depth 10
    
    Write-Host ""
    Write-Host "请求数据:" -ForegroundColor Gray
    Write-Host $jsonBody -ForegroundColor DarkGray
    Write-Host ""
    
    $response = Invoke-WebRequest -Uri $webhookUrl -Method POST -Body $jsonBody -ContentType "application/json" -UseBasicParsing
    
    $result = $response.Content | ConvertFrom-Json
    
    if ($result.errcode -eq 0) {
        Write-Host "✓ 消息发送成功！" -ForegroundColor Green
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "✅ 测试通过" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "请检查企业微信群聊，确认是否收到消息" -ForegroundColor White
        Write-Host ""
        Write-Host "如果收到消息，说明配置完全正确！" -ForegroundColor Green
    } else {
        Write-Host "✗ 消息发送失败" -ForegroundColor Red
        Write-Host ""
        Write-Host "错误码: $($result.errcode)" -ForegroundColor Red
        Write-Host "错误信息: $($result.errmsg)" -ForegroundColor Red
        Write-Host ""
        Write-Host "常见错误码:" -ForegroundColor Yellow
        Write-Host "  93000 - 参数错误，检查消息格式" -ForegroundColor Gray
        Write-Host "  45009 - 超过频率限制（20条/分钟）" -ForegroundColor Gray
        Write-Host "  93004 - 文件类型错误" -ForegroundColor Gray
    }
    
} catch {
    Write-Host "✗ 请求失败" -ForegroundColor Red
    Write-Host ""
    Write-Host "错误信息: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    
    if ($_.Exception.Response) {
        try {
            $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
            $responseBody = $reader.ReadToEnd()
            Write-Host "响应内容:" -ForegroundColor Yellow
            Write-Host $responseBody -ForegroundColor Gray
        } catch {
            Write-Host "无法读取响应内容" -ForegroundColor Gray
        }
    }
    
    Write-Host ""
    Write-Host "可能的原因:" -ForegroundColor Yellow
    Write-Host "  1. Webhook URL 不正确" -ForegroundColor Gray
    Write-Host "  2. 机器人已被删除" -ForegroundColor Gray
    Write-Host "  3. 网络连接问题" -ForegroundColor Gray
    Write-Host "  4. 企业微信 API 服务异常" -ForegroundColor Gray
}

Write-Host ""
Write-Host "提示: 可以多次运行此脚本测试不同的消息类型" -ForegroundColor Cyan
Write-Host ""
