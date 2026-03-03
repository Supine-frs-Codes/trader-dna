# 测试前端部署
# 验证所有页面是否正常访问

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "测试前端部署" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$baseUrl = "https://demncbnvfuwibhhnzehz.supabase.co/functions/v1/frontend"

# 测试页面
$pages = @(
    @{Name="个人信息页"; Url="$baseUrl"; ExpectedText="个人信息"},
    @{Name="评估问卷页"; Url="$baseUrl?page=assessment"; ExpectedText="评估问卷"},
    @{Name="结果页"; Url="$baseUrl?page=result"; ExpectedText="评估结果"}
)

$allPassed = $true

foreach ($page in $pages) {
    Write-Host "测试: $($page.Name)" -ForegroundColor Yellow
    Write-Host "  URL: $($page.Url)" -ForegroundColor Gray
    
    try {
        $response = Invoke-WebRequest -Uri $page.Url -UseBasicParsing
        
        if ($response.StatusCode -eq 200) {
            Write-Host "  ✓ HTTP 状态: 200 OK" -ForegroundColor Green
            
            # 检查内容类型
            $contentType = $response.Headers['Content-Type']
            if ($contentType -like "*text/html*") {
                Write-Host "  ✓ Content-Type: $contentType" -ForegroundColor Green
            } else {
                Write-Host "  ⚠️  Content-Type: $contentType (预期 text/html)" -ForegroundColor Yellow
            }
            
            # 检查是否包含预期文本
            if ($response.Content -like "*$($page.ExpectedText)*") {
                Write-Host "  ✓ 包含预期内容: $($page.ExpectedText)" -ForegroundColor Green
            } else {
                Write-Host "  ❌ 未找到预期内容: $($page.ExpectedText)" -ForegroundColor Red
                $allPassed = $false
            }
            
            # 检查 UTF-8 编码
            if ($response.Content -like "*charset=UTF-8*" -or $response.Content -like "*charset=utf-8*") {
                Write-Host "  ✓ UTF-8 编码声明正确" -ForegroundColor Green
            } else {
                Write-Host "  ⚠️  未找到 UTF-8 编码声明" -ForegroundColor Yellow
            }
            
        } else {
            Write-Host "  ❌ HTTP 状态: $($response.StatusCode)" -ForegroundColor Red
            $allPassed = $false
        }
        
    } catch {
        Write-Host "  ❌ 请求失败: $_" -ForegroundColor Red
        $allPassed = $false
    }
    
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "测试总结" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($allPassed) {
    Write-Host "✅ 所有测试通过！" -ForegroundColor Green
    Write-Host ""
    Write-Host "前端已成功部署，可以访问：" -ForegroundColor Green
    Write-Host "  $baseUrl" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "下一步：" -ForegroundColor Yellow
    Write-Host "  1. 在浏览器中打开上述 URL" -ForegroundColor White
    Write-Host "  2. 测试完整的评估流程" -ForegroundColor White
    Write-Host "  3. 验证数据提交和 PDF 生成" -ForegroundColor White
} else {
    Write-Host "❌ 部分测试失败" -ForegroundColor Red
    Write-Host ""
    Write-Host "请检查：" -ForegroundColor Yellow
    Write-Host "  1. Edge Function 是否正确部署" -ForegroundColor White
    Write-Host "  2. 查看 Supabase Dashboard 日志" -ForegroundColor White
}

Write-Host ""
