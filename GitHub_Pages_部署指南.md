# GitHub Pages 部署指南

## ✅ 前后端连接已配置完成

你的项目已经正确配置了前后端连接：

### 前端配置（config.js）
```javascript
supabaseUrl: 'https://demncbnvfuwibhhnzehz.supabase.co'
supabaseAnonKey: 'eyJhbGci...' // 已配置
apiEndpoint: 'https://demncbnvfuwibhhnzehz.supabase.co/functions/v1/submit-assessment'
```

### 后端（Supabase）
- ✅ Edge Function 已部署
- ✅ 数据库已配置
- ✅ PDF 生成已配置
- ✅ 企业微信通知已配置
- ✅ CORS 已启用（允许跨域请求）

## 工作原理

```
用户浏览器
    ↓ 访问
GitHub Pages (静态 HTML/CSS/JS)
    ↓ JavaScript fetch()
Supabase Edge Functions (API)
    ↓ 处理数据
Supabase Database + Storage
    ↓ 通知
企业微信 Webhook
```

## 部署步骤

### 方案 1: 使用现有的 GitHub Actions（推荐）

项目已经有 `.github/workflows/deploy.yml`，只需推送代码即可自动部署。

```powershell
# 1. 确保代码已提交
git add .
git commit -m "Deploy frontend to GitHub Pages"

# 2. 推送到 GitHub
git push origin main

# 3. GitHub Actions 会自动部署
# 访问 https://github.com/你的用户名/仓库名/actions 查看部署状态
```

部署完成后访问：
```
https://你的用户名.github.io/仓库名/personal-info.html
```

### 方案 2: 手动启用 GitHub Pages

如果没有 GitHub Actions：

1. 访问仓库 Settings → Pages
2. Source: Deploy from a branch
3. Branch: `main`
4. Folder: `/交易员性格能力评估（Trader DNA）/Front`
5. 点击 Save

等待 1-2 分钟后访问：
```
https://你的用户名.github.io/仓库名/personal-info.html
```

## CORS 配置（已完成）

Supabase Edge Function 已经配置了 CORS：

```typescript
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",  // 允许所有域名
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, GET, OPTIONS, PUT, DELETE",
};
```

这意味着：
- ✅ GitHub Pages 可以调用 Supabase API
- ✅ 任何域名都可以访问（包括本地测试）
- ✅ 无需额外配置

## 安全性说明

### Anon Key 是公开的
- ✅ 这是正常的，Anon Key 设计为公开使用
- ✅ 数据库有 RLS（Row Level Security）保护
- ✅ 敏感操作需要 Service Role Key（仅在后端使用）

### 前端只能做什么
- ✅ 提交评估数据到 Edge Function
- ✅ 读取公开的 Storage 文件（PDF）
- ❌ 不能直接访问数据库
- ❌ 不能访问飞书 API
- ❌ 不能访问企业微信 Webhook

所有敏感操作都在 Edge Function 中完成。

## 测试连接

部署后，测试完整流程：

1. **访问入口页面**
   ```
   https://你的用户名.github.io/仓库名/personal-info.html
   ```

2. **填写个人信息**
   - 姓名
   - 微信号

3. **完成评估问卷**
   - 回答所有问题

4. **查看结果**
   - 显示画像类型
   - 显示五维得分

5. **验证后端集成**
   - 检查企业微信是否收到通知
   - 检查 PDF 是否生成
   - 检查飞书 Bitable 是否同步

## 故障排查

### 前端无法连接后端

**检查浏览器控制台（F12）：**

```javascript
// 如果看到 CORS 错误
// ❌ Access to fetch at '...' from origin '...' has been blocked by CORS policy

// 解决方案：检查 Edge Function 的 CORS 配置
```

**检查 API 端点：**

```powershell
# 测试 API 是否可访问
curl -X POST "https://demncbnvfuwibhhnzehz.supabase.co/functions/v1/submit-assessment" `
  -H "Content-Type: application/json" `
  -d '{"name":"测试","wechat":"test123","scores":{"R":50,"E":50,"L":50,"F":50,"A":50},"persona":"交易小白·潜力股"}'
```

### 配置未生效

**检查 config.js 是否正确加载：**

在浏览器控制台输入：
```javascript
console.log(APP_CONFIG)
```

应该看到：
```javascript
{
  supabaseUrl: "https://demncbnvfuwibhhnzehz.supabase.co",
  supabaseAnonKey: "eyJhbGci...",
  apiEndpoint: "https://demncbnvfuwibhhnzehz.supabase.co/functions/v1/submit-assessment"
}
```

## 自定义域名（可选）

如果想使用自己的域名（如 `assessment.deltapex.com`）：

1. 在 GitHub Pages 设置中添加自定义域名
2. 在域名提供商添加 CNAME 记录：
   ```
   assessment.deltapex.com → 你的用户名.github.io
   ```
3. 等待 DNS 生效（几分钟到几小时）

## 总结

✅ **前后端连接已完全配置好**
- 前端：GitHub Pages（静态托管）
- 后端：Supabase（API + 数据库 + 存储）
- 连接：JavaScript fetch() + CORS

✅ **无需额外配置**
- config.js 已设置正确的 URL 和 Key
- CORS 已启用
- API 端点已配置

✅ **立即可用**
- 推送代码到 GitHub
- GitHub Actions 自动部署
- 用户访问 GitHub Pages URL
- 前端调用 Supabase API
- 完整流程运行

需要我帮你检查 GitHub Actions 配置吗？

