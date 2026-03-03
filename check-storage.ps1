# 检查 Supabase Storage 配置

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  检查 Supabase Storage 配置" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 读取 .env 文件
if (-not (Test-Path ".env")) {
    Write-Host "✗ 错误: 找不到 .env 文件" -ForegroundColor Red
    exit 1
}

$envContent = Get-Content ".env" -Raw
$supabaseUrl = if ($envContent -match 'SUPABASE_URL=(.+)') { $matches[1].Trim() } else { $null }
$supabaseKey = if ($envContent -match 'SUPABASE_SERVICE_ROLE_KEY=(.+)') { $matches[1].Trim() } else { $null }

if (-not $supabaseUrl -or -not $supabaseKey) {
    Write-Host "✗ 错误: 无法从 .env 读取 Supabase 配置" -ForegroundColor Red
    exit 1
}

Write-Host "✓ Supabase URL: $supabaseUrl" -ForegroundColor Green
Write-Host ""

# 检查 Storage Buckets
Write-Host "检查 Storage Buckets..." -ForegroundColor Cyan

try {
    $bucketsUrl = "$supabaseUrl/storage/v1/bucket"
    
    $response = Invoke-RestMethod -Uri $bucketsUrl `
        -Method Get `
        -Headers @{
            "apikey" = $supabaseKey
            "Authorization" = "Bearer $supabaseKey"
        }

    Write-Host ""
    Write-Host "现有 Buckets:" -ForegroundColor Yellow
    
    $foundAssessmentBucket = $false
    
    foreach ($bucket in $response) {
        $status = if ($bucket.public) { "Public" } else { "Private" }
        Write-Host "  - $($bucket.name) ($status)" -ForegroundColor White
        
        if ($bucket.name -eq "assessment-reports") {
            $foundAssessmentBucket = $true
            Write-Host "    ✓ 找到 assessment-reports bucket" -ForegroundColor Green
        }
    }
    
    Write-Host ""
    
    if (-not $foundAssessmentBucket) {
        Write-Host "❌ 未找到 'assessment-reports' bucket" -ForegroundColor Red
        Write-Host ""
        Write-Host "请按以下步骤创建 Bucket:" -ForegroundColor Yellow
        Write-Host "1. 登录 Supabase Dashboard: https://app.supabase.com" -ForegroundColor Cyan
        Write-Host "2. 选择您的项目" -ForegroundColor Cyan
        Write-Host "3. 点击左侧菜单 'Storage'" -ForegroundColor Cyan
        Write-Host "4. 点击 'New bucket' 按钮" -ForegroundColor Cyan
        Write-Host "5. 填写信息:" -ForegroundColor Cyan
        Write-Host "   - Name: assessment-reports" -ForegroundColor White
        Write-Host "   - Public: 不勾选 (Private)" -ForegroundColor White
        Write-Host "6. 点击 'Create bucket'" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "或者运行以下命令自动创建:" -ForegroundColor Yellow
        Write-Host "  .\create-storage-bucket.ps1" -ForegroundColor Cyan
    } else {
        Write-Host "✅ Storage 配置正确" -ForegroundColor Green
        
        # 尝试列出文件
        Write-Host ""
        Write-Host "检查 reports 文件夹..." -ForegroundColor Cyan
        
        try {
            $filesUrl = "$supabaseUrl/storage/v1/object/list/assessment-reports/reports"
            
            $files = Invoke-RestMethod -Uri $filesUrl `
                -Method Post `
                -Headers @{
                    "apikey" = $supabaseKey
                    "Authorization" = "Bearer $supabaseKey"
                    "Content-Type" = "application/json"
                } `
                -Body '{}'
            
            if ($files -and $files.Count -gt 0) {
                Write-Host "  找到 $($files.Count) 个文件:" -ForegroundColor Green
                $files | Select-Object -First 5 | ForEach-Object {
                    Write-Host "    - $($_.name) ($([math]::Round($_.metadata.size / 1024, 2)) KB)" -ForegroundColor White
                }
                if ($files.Count -gt 5) {
                    Write-Host "    ... 还有 $($files.Count - 5) 个文件" -ForegroundColor Gray
                }
            } else {
                Write-Host "  文件夹为空（这是正常的，如果还没有生成过报告）" -ForegroundColor Yellow
            }
        } catch {
            Write-Host "  无法列出文件（可能是权限问题或文件夹不存在）" -ForegroundColor Yellow
        }
    }

} catch {
    Write-Host "✗ 检查失败: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "可能的原因:" -ForegroundColor Yellow
    Write-Host "1. Service Role Key 不正确" -ForegroundColor White
    Write-Host "2. Supabase 项目配置有问题" -ForegroundColor White
    Write-Host "3. 网络连接问题" -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
