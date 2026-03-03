# 部署前端到 Supabase Storage
# 将前端文件上传到 Supabase Storage 并配置为公开访问

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "部署前端到 Supabase Storage" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 从环境变量读取配置
$envFile = ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            $key = $matches[1].Trim()
            $value = $matches[2].Trim()
            [Environment]::SetEnvironmentVariable($key, $value, "Process")
        }
    }
}

$supabaseUrl = $env:SUPABASE_URL
$supabaseKey = $env:SUPABASE_SERVICE_ROLE_KEY
$supabaseAnonKey = $env:SUPABASE_ANON_KEY

if (-not $supabaseUrl -or -not $supabaseKey) {
    Write-Host "❌ 缺少 Supabase 配置" -ForegroundColor Red
    Write-Host "请检查 .env 文件中的 SUPABASE_URL 和 SUPABASE_SERVICE_ROLE_KEY" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Supabase URL: $supabaseUrl" -ForegroundColor Green
Write-Host ""

# 前端文件目录
$frontendDir = "交易员性格能力评估（Trader DNA）/Front"

if (-not (Test-Path $frontendDir)) {
    Write-Host "❌ 前端目录不存在: $frontendDir" -ForegroundColor Red
    exit 1
}

Write-Host "前端目录: $frontendDir" -ForegroundColor Yellow
Write-Host ""

# Bucket 名称
$bucketName = "frontend-files"

Write-Host "检查 Bucket: $bucketName" -ForegroundColor Yellow

# 检查 bucket 是否存在
try {
    $checkUrl = "$supabaseUrl/storage/v1/bucket/$bucketName"
    $response = Invoke-RestMethod -Uri $checkUrl -Method GET -Headers @{
        "apikey" = $supabaseKey
        "Authorization" = "Bearer $supabaseKey"
    } -ErrorAction Stop
    
    Write-Host "✓ Bucket 已存在" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Bucket 不存在，正在创建..." -ForegroundColor Yellow
    
    try {
        $createUrl = "$supabaseUrl/storage/v1/bucket"
        $body = @{
            name = $bucketName
            public = $true
            file_size_limit = 52428800  # 50MB
            allowed_mime_types = $null
        } | ConvertTo-Json
        
        $response = Invoke-RestMethod -Uri $createUrl -Method POST -Headers @{
            "apikey" = $supabaseKey
            "Authorization" = "Bearer $supabaseKey"
            "Content-Type" = "application/json"
        } -Body $body
        
        Write-Host "✓ Bucket 创建成功" -ForegroundColor Green
    } catch {
        Write-Host "❌ 创建 Bucket 失败: $_" -ForegroundColor Red
        Write-Host ""
        Write-Host "请手动在 Supabase Dashboard 中创建 Bucket:" -ForegroundColor Yellow
        Write-Host "  1. 访问: https://supabase.com/dashboard/project/demncbnvfuwibhhnzehz/storage" -ForegroundColor White
        Write-Host "  2. 点击 'New bucket'" -ForegroundColor White
        Write-Host "  3. Name: $bucketName" -ForegroundColor White
        Write-Host "  4. 勾选 'Public bucket'" -ForegroundColor White
        Write-Host "  5. 点击 'Create bucket'" -ForegroundColor White
        Write-Host ""
        Write-Host "创建后重新运行此脚本" -ForegroundColor Yellow
        exit 1
    }
}

Write-Host ""

# 需要上传的文件
$files = @(
    @{Path="personal-info.html"; ContentType="text/html; charset=utf-8"},
    @{Path="assessment.html"; ContentType="text/html; charset=utf-8"},
    @{Path="result.html"; ContentType="text/html; charset=utf-8"},
    @{Path="sample.html"; ContentType="text/html; charset=utf-8"},
    @{Path="config.js"; ContentType="application/javascript; charset=utf-8"},
    @{Path="calculator.js"; ContentType="application/javascript; charset=utf-8"},
    @{Path="data/questions.json"; ContentType="application/json; charset=utf-8"}
)

Write-Host "准备上传 $($files.Count) 个文件..." -ForegroundColor Yellow
Write-Host ""

$uploadedFiles = @()
$failedFiles = @()

foreach ($file in $files) {
    $filePath = Join-Path $frontendDir $file.Path
    
    if (-not (Test-Path $filePath)) {
        Write-Host "⚠️  文件不存在: $($file.Path)" -ForegroundColor Yellow
        $failedFiles += $file.Path
        continue
    }

    Write-Host "上传: $($file.Path)..." -ForegroundColor Gray
    
    try {
        # 读取文件内容
        $content = Get-Content $filePath -Raw -Encoding UTF8
        
        # 如果是 config.js，替换配置
        if ($file.Path -eq "config.js") {
            Write-Host "  替换 Supabase 配置..." -ForegroundColor Gray
            $content = $content -replace "const SUPABASE_URL = '.*'", "const SUPABASE_URL = '$supabaseUrl'"
            $content = $content -replace "const SUPABASE_ANON_KEY = '.*'", "const SUPABASE_ANON_KEY = '$supabaseAnonKey'"
        }
        
        # 上传到 Storage
        $storagePath = $file.Path -replace '\\', '/'
        $uploadUrl = "$supabaseUrl/storage/v1/object/$bucketName/$storagePath"
        
        # 先尝试删除旧文件（如果存在）
        try {
            Invoke-RestMethod -Uri $uploadUrl -Method DELETE -Headers @{
                "apikey" = $supabaseKey
                "Authorization" = "Bearer $supabaseKey"
            } -ErrorAction SilentlyContinue | Out-Null
        } catch {
            # 忽略删除错误
        }
        
        # 上传新文件
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($content)
        $response = Invoke-RestMethod -Uri $uploadUrl -Method POST -Headers @{
            "apikey" = $supabaseKey
            "Authorization" = "Bearer $supabaseKey"
            "Content-Type" = $file.ContentType
            "Cache-Control" = "3600"
            "x-upsert" = "true"
        } -Body $bytes -ContentType $file.ContentType
        
        Write-Host "  ✓ 上传成功" -ForegroundColor Green
        $uploadedFiles += $file.Path
        
    } catch {
        Write-Host "  ❌ 上传失败: $_" -ForegroundColor Red
        $failedFiles += $file.Path
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "上传完成" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "成功: $($uploadedFiles.Count) 个文件" -ForegroundColor Green
if ($failedFiles.Count -gt 0) {
    Write-Host "失败: $($failedFiles.Count) 个文件" -ForegroundColor Red
    Write-Host ""
    Write-Host "失败的文件:" -ForegroundColor Yellow
    $failedFiles | ForEach-Object { Write-Host "  - $_" -ForegroundColor Gray }
}

Write-Host ""

if ($uploadedFiles.Count -gt 0) {
    Write-Host "✅ 前端已成功部署！" -ForegroundColor Green
    Write-Host ""
    Write-Host "访问 URL:" -ForegroundColor Yellow
    Write-Host "  $supabaseUrl/storage/v1/object/public/$bucketName/personal-info.html" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "其他页面:" -ForegroundColor Yellow
    Write-Host "  评估问卷: $supabaseUrl/storage/v1/object/public/$bucketName/assessment.html" -ForegroundColor Gray
    Write-Host "  结果页面: $supabaseUrl/storage/v1/object/public/$bucketName/result.html" -ForegroundColor Gray
    Write-Host ""
    Write-Host "下一步:" -ForegroundColor Yellow
    Write-Host "  1. 在浏览器中打开入口 URL" -ForegroundColor White
    Write-Host "  2. 测试完整的评估流程" -ForegroundColor White
    Write-Host "  3. 验证数据提交和 PDF 生成" -ForegroundColor White
} else {
    Write-Host "❌ 没有文件上传成功" -ForegroundColor Red
}

Write-Host ""
