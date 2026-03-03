# PDF 问题综合诊断脚本

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PDF 功能综合诊断" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allGood = $true

# 1. 检查 .env 文件
Write-Host "[1/5] 检查环境配置..." -ForegroundColor Cyan

if (-not (Test-Path ".env")) {
    Write-Host "  ✗ .env 文件不存在" -ForegroundColor Red
    $allGood = $false
} else {
    $envContent = Get-Content ".env" -Raw
    $supabaseUrl = if ($envContent -match 'SUPABASE_URL=(.+)') { $matches[1].Trim() } else { $null }
    $supabaseServiceKey = if ($envContent -match 'SUPABASE_SERVICE_ROLE_KEY=(.+)') { $matches[1].Trim() } else { $null }
    
    if ($supabaseUrl) {
        Write-Host "  ✓ SUPABASE_URL 已配置" -ForegroundColor Green
    } else {
        Write-Host "  ✗ SUPABASE_URL 未配置" -ForegroundColor Red
        $allGood = $false
    }
    
    if ($supabaseServiceKey) {
        Write-Host "  ✓ SUPABASE_SERVICE_ROLE_KEY 已配置" -ForegroundColor Green
    } else {
        Write-Host "  ✗ SUPABASE_SERVICE_ROLE_KEY 未配置" -ForegroundColor Red
        $allGood = $false
    }
}

Write-Host ""

# 2. 检查数据库表结构
Write-Host "[2/5] 检查数据库表结构..." -ForegroundColor Cyan

if ($supabaseUrl -and $supabaseServiceKey) {
    try {
        $query = "SELECT column_name FROM information_schema.columns WHERE table_name = 'assessments' AND column_name IN ('pdf_generated', 'pdf_url')"
        
        $checkUrl = "$supabaseUrl/rest/v1/rpc/exec_sql"
        
        # 注意：这个查询可能不工作，因为 exec_sql 可能不存在
        # 我们改用直接查询表的方式
        
        $tableUrl = "$supabaseUrl/rest/v1/assessments?select=pdf_generated,pdf_url&limit=1"
        
        $response = Invoke-RestMethod -Uri $tableUrl `
            -Method Get `
            -Headers @{
                "apikey" = $supabaseServiceKey
                "Authorization" = "Bearer $supabaseServiceKey"
            } -ErrorAction Stop
        
        Write-Host "  ✓ pdf_generated 字段存在" -ForegroundColor Green
        Write-Host "  ✓ pdf_url 字段存在" -ForegroundColor Green
    } catch {
        if ($_.Exception.Message -like "*column*does not exist*") {
            Write-Host "  ✗ PDF 字段不存在，需要运行迁移" -ForegroundColor Red
            Write-Host "    运行: 在 Supabase Dashboard > SQL Editor 中执行" -ForegroundColor Yellow
            Write-Host "    文件: supabase/migrations/002_add_pdf_fields.sql" -ForegroundColor Yellow
            $allGood = $false
        } else {
            Write-Host "  ⚠️  无法检查表结构: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "  ⊘ 跳过（环境配置缺失）" -ForegroundColor Gray
}

Write-Host ""

# 3. 检查 Storage Bucket
Write-Host "[3/5] 检查 Storage Bucket..." -ForegroundColor Cyan

if ($supabaseUrl -and $supabaseServiceKey) {
    try {
        $bucketsUrl = "$supabaseUrl/storage/v1/bucket"
        
        $buckets = Invoke-RestMethod -Uri $bucketsUrl `
            -Method Get `
            -Headers @{
                "apikey" = $supabaseServiceKey
                "Authorization" = "Bearer $supabaseServiceKey"
            } -ErrorAction Stop
        
        $foundBucket = $buckets | Where-Object { $_.name -eq "assessment-reports" }
        
        if ($foundBucket) {
            Write-Host "  ✓ assessment-reports bucket 存在" -ForegroundColor Green
            $bucketType = if ($foundBucket.public) { "Public" } else { "Private" }
            Write-Host "    类型: $bucketType" -ForegroundColor White
        } else {
            Write-Host "  ✗ assessment-reports bucket 不存在" -ForegroundColor Red
            Write-Host "    运行: .\create-storage-bucket.ps1" -ForegroundColor Yellow
            $allGood = $false
        }
    } catch {
        Write-Host "  ✗ 无法检查 Storage: $($_.Exception.Message)" -ForegroundColor Red
        $allGood = $false
    }
} else {
    Write-Host "  ⊘ 跳过（环境配置缺失）" -ForegroundColor Gray
}

Write-Host ""

# 4. 检查 Edge Function 部署
Write-Host "[4/5] 检查 Edge Function..." -ForegroundColor Cyan

$pdfTsPath = "supabase/functions/submit-assessment/pdf.ts"
if (Test-Path $pdfTsPath) {
    Write-Host "  ✓ pdf.ts 文件存在" -ForegroundColor Green
} else {
    Write-Host "  ✗ pdf.ts 文件不存在" -ForegroundColor Red
    $allGood = $false
}

$indexTsPath = "supabase/functions/submit-assessment/index.ts"
if (Test-Path $indexTsPath) {
    $indexContent = Get-Content $indexTsPath -Raw
    if ($indexContent -like "*generateAndUploadPDF*") {
        Write-Host "  ✓ index.ts 已集成 PDF 生成" -ForegroundColor Green
    } else {
        Write-Host "  ✗ index.ts 未集成 PDF 生成" -ForegroundColor Red
        $allGood = $false
    }
} else {
    Write-Host "  ✗ index.ts 文件不存在" -ForegroundColor Red
    $allGood = $false
}

Write-Host "  ⚠️  需要重新部署 Edge Function" -ForegroundColor Yellow
Write-Host "    运行: supabase functions deploy submit-assessment" -ForegroundColor Yellow

Write-Host ""

# 5. 测试连接
Write-Host "[5/5] 测试 API 连接..." -ForegroundColor Cyan

if ($supabaseUrl -and $supabaseServiceKey) {
    try {
        $healthUrl = "$supabaseUrl/rest/v1/"
        
        $response = Invoke-RestMethod -Uri $healthUrl `
            -Method Get `
            -Headers @{
                "apikey" = $supabaseServiceKey
                "Authorization" = "Bearer $supabaseServiceKey"
            } -ErrorAction Stop
        
        Write-Host "  ✓ API 连接正常" -ForegroundColor Green
    } catch {
        Write-Host "  ✗ API 连接失败: $($_.Exception.Message)" -ForegroundColor Red
        $allGood = $false
    }
} else {
    Write-Host "  ⊘ 跳过（环境配置缺失）" -ForegroundColor Gray
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 总结
if ($allGood) {
    Write-Host "✅ 所有检查通过！" -ForegroundColor Green
    Write-Host ""
    Write-Host "下一步:" -ForegroundColor Yellow
    Write-Host "1. 重新部署 Edge Function:" -ForegroundColor Cyan
    Write-Host "   supabase functions deploy submit-assessment" -ForegroundColor White
    Write-Host ""
    Write-Host "2. 测试 PDF 生成:" -ForegroundColor Cyan
    Write-Host "   .\test-pdf-generation.ps1" -ForegroundColor White
} else {
    Write-Host "❌ 发现问题，请按照上述提示修复" -ForegroundColor Red
    Write-Host ""
    Write-Host "常见修复步骤:" -ForegroundColor Yellow
    Write-Host "1. 创建 Storage Bucket:" -ForegroundColor Cyan
    Write-Host "   .\create-storage-bucket.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "2. 运行数据库迁移:" -ForegroundColor Cyan
    Write-Host "   在 Supabase Dashboard > SQL Editor 中执行" -ForegroundColor White
    Write-Host "   supabase/migrations/002_add_pdf_fields.sql" -ForegroundColor White
    Write-Host ""
    Write-Host "3. 部署 Edge Function:" -ForegroundColor Cyan
    Write-Host "   supabase functions deploy submit-assessment" -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
