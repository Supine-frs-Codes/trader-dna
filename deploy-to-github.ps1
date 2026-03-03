# 部署到 GitHub Pages
# 初始化 Git 仓库并推送到 GitHub

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "部署到 GitHub Pages" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查是否已经是 Git 仓库
if (Test-Path ".git") {
    Write-Host "✓ Git 仓库已存在" -ForegroundColor Green
} else {
    Write-Host "初始化 Git 仓库..." -ForegroundColor Yellow
    git init
    Write-Host "✓ Git 仓库初始化完成" -ForegroundColor Green
}

Write-Host ""

# 检查是否有远程仓库
$remotes = git remote
if ($remotes -contains "origin") {
    $remoteUrl = git remote get-url origin
    Write-Host "✓ 远程仓库已配置: $remoteUrl" -ForegroundColor Green
} else {
    Write-Host "⚠️  未配置远程仓库" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "请按照以下步骤操作：" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. 在 GitHub 上创建新仓库" -ForegroundColor White
    Write-Host "   访问: https://github.com/new" -ForegroundColor Cyan
    Write-Host "   - Repository name: trader-dna（或其他名称）" -ForegroundColor Gray
    Write-Host "   - Public（公开仓库，GitHub Pages 免费）" -ForegroundColor Gray
    Write-Host "   - 不要勾选 'Initialize this repository with a README'" -ForegroundColor Gray
    Write-Host ""
    Write-Host "2. 创建后，复制仓库 URL（例如：https://github.com/用户名/trader-dna.git）" -ForegroundColor White
    Write-Host ""
    
    $repoUrl = Read-Host "请输入 GitHub 仓库 URL"
    
    if ($repoUrl) {
        git remote add origin $repoUrl
        Write-Host "✓ 远程仓库已配置" -ForegroundColor Green
    } else {
        Write-Host "❌ 未输入仓库 URL，退出" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# 检查 .gitignore
if (-not (Test-Path ".gitignore")) {
    Write-Host "创建 .gitignore 文件..." -ForegroundColor Yellow
    @"
# 环境变量
.env
.env.local

# Node modules
node_modules/
supabase/node_modules/

# 日志
*.log
npm-debug.log*

# 操作系统
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/

# Supabase 本地
.supabase/

# 临时文件
*.tmp
*.temp
"@ | Out-File -FilePath ".gitignore" -Encoding UTF8
    Write-Host "✓ .gitignore 创建完成" -ForegroundColor Green
}

Write-Host ""

# 添加所有文件
Write-Host "添加文件到 Git..." -ForegroundColor Yellow
git add .

Write-Host ""

# 检查是否有更改
$status = git status --porcelain
if (-not $status) {
    Write-Host "✓ 没有新的更改需要提交" -ForegroundColor Green
} else {
    Write-Host "提交更改..." -ForegroundColor Yellow
    git commit -m "Deploy frontend to GitHub Pages"
    Write-Host "✓ 更改已提交" -ForegroundColor Green
}

Write-Host ""

# 检查分支
$currentBranch = git branch --show-current
if ($currentBranch -ne "main") {
    Write-Host "切换到 main 分支..." -ForegroundColor Yellow
    git branch -M main
    Write-Host "✓ 已切换到 main 分支" -ForegroundColor Green
}

Write-Host ""

# 推送到 GitHub
Write-Host "推送到 GitHub..." -ForegroundColor Yellow
Write-Host ""

try {
    git push -u origin main
    Write-Host ""
    Write-Host "✅ 推送成功！" -ForegroundColor Green
} catch {
    Write-Host ""
    Write-Host "⚠️  推送失败，可能需要身份验证" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "请尝试以下方法之一：" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "方法 1: 使用 GitHub CLI" -ForegroundColor White
    Write-Host "  gh auth login" -ForegroundColor Cyan
    Write-Host "  git push -u origin main" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "方法 2: 使用 Personal Access Token" -ForegroundColor White
    Write-Host "  1. 访问 https://github.com/settings/tokens" -ForegroundColor Cyan
    Write-Host "  2. 生成新 token（勾选 repo 权限）" -ForegroundColor Cyan
    Write-Host "  3. 使用 token 作为密码推送" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "配置 GitHub Pages" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$remoteUrl = git remote get-url origin
$repoPath = $remoteUrl -replace '\.git$', '' -replace 'https://github.com/', ''

Write-Host "下一步：配置 GitHub Secrets" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. 访问仓库设置页面：" -ForegroundColor White
Write-Host "   https://github.com/$repoPath/settings/secrets/actions" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. 点击 'New repository secret'，添加以下 secrets：" -ForegroundColor White
Write-Host ""
Write-Host "   Secret 1:" -ForegroundColor Gray
Write-Host "   Name: SUPABASE_URL" -ForegroundColor Cyan
Write-Host "   Value: https://demncbnvfuwibhhnzehz.supabase.co" -ForegroundColor Cyan
Write-Host ""
Write-Host "   Secret 2:" -ForegroundColor Gray
Write-Host "   Name: SUPABASE_ANON_KEY" -ForegroundColor Cyan
Write-Host "   Value: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRlbW5jYm52ZnV3aWJoaG56ZWh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI1MzU5NTUsImV4cCI6MjA4ODExMTk1NX0.j5ovvRdd3b6zNwClY2TwcI3RsBWt36lKkHbM-rVdZOE" -ForegroundColor Cyan
Write-Host ""
Write-Host "3. 启用 GitHub Pages：" -ForegroundColor White
Write-Host "   访问: https://github.com/$repoPath/settings/pages" -ForegroundColor Cyan
Write-Host "   Source: GitHub Actions" -ForegroundColor Gray
Write-Host ""
Write-Host "4. 查看部署状态：" -ForegroundColor White
Write-Host "   访问: https://github.com/$repoPath/actions" -ForegroundColor Cyan
Write-Host ""
Write-Host "5. 部署完成后，访问网站：" -ForegroundColor White
Write-Host "   https://$($repoPath.Split('/')[0]).github.io/$($repoPath.Split('/')[1])/personal-info.html" -ForegroundColor Cyan
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "部署流程已启动！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "GitHub Actions 会自动：" -ForegroundColor Yellow
Write-Host "  1. 检测到代码推送" -ForegroundColor White
Write-Host "  2. 注入 Supabase 配置" -ForegroundColor White
Write-Host "  3. 构建并部署到 GitHub Pages" -ForegroundColor White
Write-Host "  4. 1-2 分钟后网站即可访问" -ForegroundColor White
Write-Host ""

