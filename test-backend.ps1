# Trader DNA 后端功能测试脚本
# 使用方法: .\test-backend.ps1

param(
    [string]$Mode = "menu"
)

Write-Host "🧪 Trader DNA 后端测试工具" -ForegroundColor Cyan
Write-Host ""

# 检查 .env 文件
if (-not (Test-Path ".env")) {
    Write-Host "⚠ 未找到 .env 文件" -ForegroundColor Yellow
    Write-Host "请先配置 .env 文件，填入 Supabase 配置" -ForegroundColor Yellow
    exit 1
}

# 读取环境变量
$envContent = Get-Content .env
$supabaseUrl = ($envContent | Select-String "^SUPABASE_URL=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })
$supabaseAnonKey = ($envContent | Select-String "^SUPABASE_ANON_KEY=(.+)" | ForEach-Object { $_.Matches.Groups[1].Value })

if (-not $supabaseUrl -or $supabaseUrl -eq "") {
    Write-Host "✗ SUPABASE_URL 未配置" -ForegroundColor Red
    exit 1
}

if (-not $supabaseAnonKey -or $supabaseAnonKey -eq "") {
    Write-Host "✗ SUPABASE_ANON_KEY 未配置" -ForegroundColor Red
    exit 1
}

$apiEndpoint = "$supabaseUrl/functions/v1/submit-assessment"

Write-Host "✓ 配置已加载" -ForegroundColor Green
Write-Host "  API 端点: $apiEndpoint" -ForegroundColor Gray
Write-Host ""

# 测试用例数据
$testCases = @{
    "1" = @{
        Name = "无情交易机器 (E≥80 && R≥70)"
        Data = @{
            wechat = "test_machine_$(Get-Date -Format 'HHmmss')"
            scores = @{
                R = 85
                E = 90
                L = 60
                F = 50
                A = 70
            }
            persona = "无情交易机器"
        }
    }
    "2" = @{
        Name = "交易理论大师 (L≥80 && E<30)"
        Data = @{
            wechat = "test_master_$(Get-Date -Format 'HHmmss')"
            scores = @{
                R = 50
                E = 25
                L = 85
                F = 60
                A = 40
            }
            persona = "交易理论大师"
        }
    }
    "3" = @{
        Name = "多巴胺枪手 (E<0 || R<30)"
        Data = @{
            wechat = "test_gunner_$(Get-Date -Format 'HHmmss')"
            scores = @{
                R = 20
                E = 40
                L = 30
                F = 25
                A = 30
            }
            persona = "多巴胺枪手"
        }
    }
    "4" = @{
        Name = "无效努力老黄牛 (F≥85 && L≥70)"
        Data = @{
            wechat = "test_ox_$(Get-Date -Format 'HHmmss')"
            scores = @{
                R = 50
                E = 40
                L = 75
                F = 90
                A = 45
            }
            persona = "无效努力老黄牛"
        }
    }
    "5" = @{
        Name = "交易小白·潜力股 (默认)"
        Data = @{
            wechat = "test_newbie_$(Get-Date -Format 'HHmmss')"
            scores = @{
                R = 50
                E = 50
                L = 50
                F = 50
                A = 50
            }
            persona = "交易小白·潜力股"
        }
    }
    "6" = @{
        Name = "无效请求 (缺少必填字段)"
        Data = @{
            wechat = "test_invalid"
            # 故意缺少 scores 和 persona
        }
    }
    "7" = @{
        Name = "边界值测试 (极端分数)"
        Data = @{
            wechat = "test_boundary_$(Get-Date -Format 'HHmmss')"
            scores = @{
                R = 100
                E = 100
                L = 100
                F = 100
                A = 100
            }
            persona = "无情交易机器"
        }
    }
}

function Test-API {
    param(
        [string]$TestName,
        [hashtable]$TestData
    )
    
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    Write-Host "测试: $TestName" -ForegroundColor White
    Write-Host ""
    
    # 转换为 JSON
    $jsonBody = $TestData | ConvertTo-Json -Depth 10
    
    Write-Host "请求数据:" -ForegroundColor Yellow
    Write-Host $jsonBody -ForegroundColor Gray
    Write-Host ""
    
    try {
        $headers = @{
            "Content-Type" = "application/json"
            "Authorization" = "Bearer $supabaseAnonKey"
        }
        
        Write-Host "发送请求..." -ForegroundColor Yellow
        $response = Invoke-WebRequest -Uri $apiEndpoint -Method POST -Headers $headers -Body $jsonBody -UseBasicParsing
        
        Write-Host "✓ 响应状态: $($response.StatusCode)" -ForegroundColor Green
        Write-Host ""
        Write-Host "响应内容:" -ForegroundColor Yellow
        $responseJson = $response.Content | ConvertFrom-Json
        $responseJson | ConvertTo-Json -Depth 10 | Write-Host -ForegroundColor Gray
        
        if ($responseJson.success) {
            Write-Host ""
            Write-Host "✓ 测试通过" -ForegroundColor Green
            Write-Host "  报告ID: $($responseJson.reportId)" -ForegroundColor Cyan
            if ($responseJson.errors) {
                Write-Host "  ⚠ 部分集成失败: $($responseJson.errors -join ', ')" -ForegroundColor Yellow
            }
        } else {
            Write-Host ""
            Write-Host "✗ 测试失败" -ForegroundColor Red
            if ($responseJson.errors) {
                Write-Host "  错误: $($responseJson.errors -join ', ')" -ForegroundColor Red
            }
        }
        
    } catch {
        Write-Host "✗ 请求失败" -ForegroundColor Red
        Write-Host "  错误: $($_.Exception.Message)" -ForegroundColor Red
        
        if ($_.Exception.Response) {
            $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
            $responseBody = $reader.ReadToEnd()
            Write-Host ""
            Write-Host "响应内容:" -ForegroundColor Yellow
            Write-Host $responseBody -ForegroundColor Gray
        }
    }
    
    Write-Host ""
}

# 主菜单
if ($Mode -eq "menu") {
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "选择测试场景:" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1. 无情交易机器 (E≥80 && R≥70)" -ForegroundColor White
    Write-Host "2. 交易理论大师 (L≥80 && E<30)" -ForegroundColor White
    Write-Host "3. 多巴胺枪手 (E<0 || R<30)" -ForegroundColor White
    Write-Host "4. 无效努力老黄牛 (F≥85 && L≥70)" -ForegroundColor White
    Write-Host "5. 交易小白·潜力股 (默认)" -ForegroundColor White
    Write-Host "6. 无效请求测试 (缺少必填字段)" -ForegroundColor White
    Write-Host "7. 边界值测试 (极端分数)" -ForegroundColor White
    Write-Host "8. 运行所有测试" -ForegroundColor White
    Write-Host "9. 运行单元测试 (Vitest)" -ForegroundColor White
    Write-Host "0. 退出" -ForegroundColor White
    Write-Host ""
    
    $choice = Read-Host "请输入选项 (0-9)"
    
    if ($choice -eq "0") {
        Write-Host "👋 再见！" -ForegroundColor Cyan
        exit 0
    }
    
    if ($choice -eq "8") {
        Write-Host ""
        Write-Host "🚀 运行所有测试..." -ForegroundColor Cyan
        Write-Host ""
        
        foreach ($key in $testCases.Keys | Sort-Object) {
            $testCase = $testCases[$key]
            Test-API -TestName $testCase.Name -TestData $testCase.Data
            Start-Sleep -Seconds 1
        }
        
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "✓ 所有测试完成" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Cyan
        
    } elseif ($choice -eq "9") {
        Write-Host ""
        Write-Host "🧪 运行单元测试..." -ForegroundColor Cyan
        Write-Host ""
        Set-Location supabase
        npm test
        Set-Location ..
        
    } elseif ($testCases.ContainsKey($choice)) {
        $testCase = $testCases[$choice]
        Test-API -TestName $testCase.Name -TestData $testCase.Data
        
    } else {
        Write-Host "✗ 无效选项" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "提示: 可以在 Supabase Dashboard > Table Editor 中查看数据" -ForegroundColor Cyan
Write-Host "      访问: https://app.supabase.com" -ForegroundColor Gray
Write-Host ""
