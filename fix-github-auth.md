# 修复 GitHub 推送权限问题

## 问题

```
remote: Permission to Supine-frs-Codes/trader-dna.git denied to Supine-FRS.
fatal: unable to access 'https://github.com/Supine-frs-Codes/trader-dna/': The requested URL returned error: 403
```

这表示当前 Git 配置的用户（Supine-FRS）没有权限推送到仓库（Supine-frs-Codes/trader-dna）。

## 解决方案

### 方案 1: 使用 GitHub CLI（推荐，最简单）

```powershell
# 1. 安装 GitHub CLI（如果还没有）
# 访问 https://cli.github.com/ 下载安装

# 2. 登录
gh auth login

# 按提示选择：
# - GitHub.com
# - HTTPS
# - Yes (authenticate Git with your GitHub credentials)
# - Login with a web browser

# 3. 重新推送
git push -u origin main
```

### 方案 2: 使用 Personal Access Token

```powershell
# 1. 生成 Token
# 访问: https://github.com/settings/tokens/new
# - Note: trader-dna-deploy
# - Expiration: 90 days（或自定义）
# - 勾选权限: repo（所有子选项）
# - 点击 "Generate token"
# - 复制生成的 token（只显示一次！）

# 2. 配置 Git 使用 token
git remote set-url origin https://你的token@github.com/Supine-frs-Codes/trader-dna.git

# 3. 推送
git push -u origin main
```

### 方案 3: 使用 SSH（推荐，长期使用）

```powershell
# 1. 生成 SSH 密钥（如果还没有）
ssh-keygen -t ed25519 -C "your_email@example.com"
# 按 Enter 使用默认路径
# 设置密码（可选）

# 2. 复制公钥
cat ~/.ssh/id_ed25519.pub
# 或在 Windows 上：
type $env:USERPROFILE\.ssh\id_ed25519.pub

# 3. 添加到 GitHub
# 访问: https://github.com/settings/keys
# 点击 "New SSH key"
# Title: My Computer
# Key: 粘贴刚才复制的公钥
# 点击 "Add SSH key"

# 4. 修改远程仓库 URL
git remote set-url origin git@github.com:Supine-frs-Codes/trader-dna.git

# 5. 推送
git push -u origin main
```

## 推荐流程

**最快的方法是使用 GitHub CLI：**

```powershell
# 1. 下载并安装 GitHub CLI
# https://cli.github.com/

# 2. 运行
gh auth login

# 3. 推送
git push -u origin main
```

## 推送成功后

访问以下链接完成配置：

### 1. 配置 GitHub Secrets

访问: https://github.com/Supine-frs-Codes/trader-dna/settings/secrets/actions

添加两个 secrets：

**SUPABASE_URL**
```
https://demncbnvfuwibhhnzehz.supabase.co
```

**SUPABASE_ANON_KEY**
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRlbW5jYm52ZnV3aWJoaG56ZWh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI1MzU5NTUsImV4cCI6MjA4ODExMTk1NX0.j5ovvRdd3b6zNwClY2TwcI3RsBWt36lKkHbM-rVdZOE
```

### 2. 启用 GitHub Pages

访问: https://github.com/Supine-frs-Codes/trader-dna/settings/pages

设置：
- Source: **GitHub Actions**

### 3. 查看部署状态

访问: https://github.com/Supine-frs-Codes/trader-dna/actions

等待部署完成（1-2 分钟）

### 4. 访问网站

部署完成后访问：
```
https://supine-frs-codes.github.io/trader-dna/personal-info.html
```

## 需要帮助？

如果遇到问题，请告诉我你选择了哪个方案，我会继续帮你。

