# 前端部署 - Supabase Storage 方案

## 问题说明

Supabase Edge Functions 在返回 HTML 时，Content-Type 会被强制设置为 `text/plain`，导致浏览器显示源码而不是渲染页面。

## 解决方案：使用 Supabase Storage

使用 Supabase Storage 托管静态文件，可以保证正确的 Content-Type。

## 部署步骤

### 1. 创建 Public Bucket

在 Supabase Dashboard 中：
1. 访问 Storage 页面
2. 创建新 bucket：`frontend-files`
3. 勾选 "Public bucket"

### 2. 上传文件

运行部署脚本：

```powershell
.\deploy-frontend-storage.ps1
```

### 3. 访问 URL

文件将可以通过以下 URL 访问：

```
https://demncbnvfuwibhhnzehz.supabase.co/storage/v1/object/public/frontend-files/personal-info.html
```

## 文件列表

需要上传的文件：
- personal-info.html（入口页面）
- assessment.html（评估问卷）
- result.html（结果页面）
- config.js（配置文件）
- calculator.js（计算逻辑）
- data/questions.json（问题数据）

## 优点

- ✅ 正确的 Content-Type
- ✅ 浏览器正常渲染
- ✅ 支持所有静态资源
- ✅ CDN 加速
- ✅ 免费

## 缺点

- ⚠️ URL 较长
- ⚠️ 需要手动上传文件

## 下一步

1. 创建 bucket
2. 运行部署脚本
3. 测试访问

