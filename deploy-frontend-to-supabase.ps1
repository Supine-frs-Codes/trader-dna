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

if (-not $supabaseUrl -or -not $supabaseKey) {
    Write-Host "❌ 缺少 Supabase 配置" -ForegroundColor Red
    Write-Host "请检查 .env 文件" -ForegroundColor Yellow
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

# 需要上传的文件
$files = @(
    @{Path="personal-info.html"; ContentType="text/html"},
    @{Path="assessment.html"; ContentType="text/html"},
    @{Path="result.html"; ContentType="text/html"},
    @{Path="sample.html"; ContentType="text/html"},
    @{Path="config.js"; ContentType="application/javascript"},
    @{Path="calculator.js"; ContentType="application/javascript"},
    @{Path="data/questions.json"; ContentType="application/json"}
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
            $content = $content -replace "SUPABASE_URL = '.*'", "SUPABASE_URL = '$supabaseUrl'"
            $content = $content -replace "SUPABASE_ANON_KEY = '.*'", "SUPABASE_ANON_KEY = '$($env:SUPABASE_ANON_KEY)'"
        }
        
        # 上传到 Storage
        $storagePath = "frontend/$($file.Path)"
        $uploadUrl = "$supabaseUrl/storage/v1/object/frontend-files/$storagePath"
        
        $response = Invoke-RestMethod -Uri $uploadUrl -Method POST -Headers @{
            "apikey" = $supabaseKey
            "Authorization" = "Bearer $supabaseKey"
            "Content-Type" = $file.ContentType
        } -Body ([System.Text.Encoding]::UTF8.GetBytes($content))
        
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
Write-Host "下一步:" -ForegroundColor Yellow
Write-Host "  1. 在 Supabase Dashboard 中将 Bucket 设置为 Public" -ForegroundColor White
Write-Host "  2. 访问前端 URL:" -ForegroundColor White
Write-Host "     $supabaseUrl/storage/v1/object/public/frontend-files/frontend/personal-info.html" -ForegroundColor Cyan
Write-Host ""
