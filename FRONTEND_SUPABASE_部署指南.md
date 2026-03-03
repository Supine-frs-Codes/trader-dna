# 前端部署到 Supabase 指南

## 方案选择

Supabase 本身不直接提供静态网站托管，但有以下几种方案：

### 方案 1: Supabase Storage + 公开访问（推荐，最简单）

**优点：**
- ✅ 最简单，无需额外配置
- ✅ 使用 Supabase 自己的域名
- ✅ 免费

**缺点：**
- ⚠️ URL 较长
- ⚠️ 每个文件需要单独的 URL

**适用场景：** 快速测试和分发

### 方案 2: GitHub Pages（推荐，最专业）

**优点：**
- ✅ 免费
- ✅ 自定义域名
- ✅ 自动部署
- ✅ CDN 加速

**缺点：**
- ⚠️ 需要 GitHub 账号
- ⚠️ 需要配置 GitHub Actions

**适用场景：** 生产环境

### 方案 3: Vercel/Netlify（推荐，最快）

**优点：**
- ✅ 免费
- ✅ 自动部署
- ✅ 自定义域名
- ✅ 极快的 CDN

**缺点：**
- ⚠️ 需要注册账号

**适用场景：** 生产环境，需要快速部署

### 方案 4: Edge Function 提供前端（高级）

**优点：**
- ✅ 使用 Supabase 域名
- ✅ 完全控制

**缺点：**
- ⚠️ 需要编写代码
- ⚠️ 每次请求都调用函数

**适用场景：** 需要动态内容

## 推荐方案：Supabase Storage（快速方案）

这是最快的方案，可以立即使用。

### 步骤 1: 创建 Public Bucket

1. 访问 Supabase Dashboard
   ```
   https://supabase.com/dashboard/project/demncbnvfuwibhhnzehz/storage
   ```

2. 点击 "New bucket"

3. 填写信息：
   - Name: `frontend`
   - Public bucket: ✅ 勾选
   - File size limit: 50MB
   - Allowed MIME types: 留空（允许所有）

4. 点击 "Create bucket"

### 步骤 2: 上传前端文件

**方式 A: 使用 Dashboard（推荐）**

1. 进入 `frontend` bucket

2. 点击 "Upload file"

3. 上传以下文件：
   ```
   personal-info.html
   assessment.html
   result.html
   sample.html
   config.js
   calculator.js
   data/questions.json
   ```

4. 确保所有文件都上传成功

**方式 B: 使用脚本**

```powershell
# 运行上传脚本
.\upload-frontend-to-storage.ps1
```

### 步骤 3: 更新 config.js

在上传前，需要更新 `config.js` 中的配置：

```javascript
// config.js
const SUPABASE_URL = 'https://demncbnvfuwibhhnzehz.supabase.co'
const SUPABASE_ANON_KEY = 'your_anon_key_here'
```

### 步骤 4: 获取访问 URL

上传后，文件的 URL 格式为：

```
https://demncbnvfuwibhhnzehz.supabase.co/storage/v1/object/public/frontend/personal-info.html
```

**入口页面 URL：**
```
https://demncbnvfuwibhhnzehz.supabase.co/storage/v1/object/public/frontend/personal-info.html
```

### 步骤 5: 测试访问

在浏览器中打开入口页面 URL，测试功能是否正常。

## 问题：相对路径

使用 Storage 托管时，HTML 文件中的相对路径可能需要调整。

### 解决方案 1: 修改 HTML 中的路径

在 `personal-info.html` 中：

```html
<!-- 修改前 -->
<script src="config.js"></script>

<!-- 修改后 -->
<script src="https://demncbnvfuwibhhnzehz.supabase.co/storage/v1/object/public/frontend/config.js"></script>
```

### 解决方案 2: 使用绝对路径

在所有 HTML 文件中使用完整的 URL。

## 更好的方案：GitHub Pages

如果您想要一个更专业的解决方案，我强烈推荐使用 GitHub Pages：

### 优点

- ✅ 简短的 URL：`https://yourusername.github.io/trader-dna/`
- ✅ 自动部署
- ✅ 免费 HTTPS
- ✅ 可以绑定自定义域名

### 快速设置

1. **创建 GitHub 仓库**
   - 访问 https://github.com/new
   - 仓库名：`trader-dna`
   - Public

2. **上传前端文件**
   ```bash
   git init
   git add 交易员性格能力评估（Trader DNA）/Front/*
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/yourusername/trader-dna.git
   git push -u origin main
   ```

3. **启用 GitHub Pages**
   - 进入仓库 Settings
   - 找到 Pages 部分
   - Source: Deploy from a branch
   - Branch: main / root
   - 点击 Save

4. **访问网站**
   ```
   https://yourusername.github.io/trader-dna/personal-info.html
   ```

## 最快方案：立即可用的 URL

如果您只是想快速测试，可以使用以下方案：

### 使用 Supabase Edge Function 提供前端

我可以创建一个 Edge Function 来提供前端文件，这样您就可以使用：

```
https://demncbnvfuwibhhnzehz.supabase.co/functions/v1/frontend
```

这个 URL 会自动重定向到入口页面。

**是否需要我创建这个 Edge Function？**

## 推荐的最终方案

根据您的需求，我推荐：

### 短期（立即使用）

使用 Supabase Storage：
```
https://demncbnvfuwibhhnzehz.supabase.co/storage/v1/object/public/frontend/personal-info.html
```

### 长期（生产环境）

使用 GitHub Pages 或 Vercel：
```
https://yourusername.github.io/trader-dna/
或
https://trader-dna.vercel.app/
```

## 下一步

请告诉我您想使用哪个方案：

1. **Supabase Storage** - 我会帮您上传文件并配置
2. **GitHub Pages** - 我会帮您创建部署脚本
3. **Edge Function** - 我会创建一个 Function 来提供前端
4. **Vercel/Netlify** - 我会提供部署指南

您想使用哪个方案？
