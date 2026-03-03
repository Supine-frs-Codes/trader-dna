# Edge Function 部署指南

本指南帮助你部署 Trader DNA 的 Edge Function 到 Supabase。

## ⚠️ 当前问题

你遇到的 **404 错误** 说明 Edge Function 还没有部署到 Supabase。

```
错误: Response status code does not indicate success: 404 (Not Found)
```

这是正常的，因为 Edge Function 需要手动部署。

---

## 📋 部署前准备

### 1. 确认已完成

- ✓ 数据库已部署（assessments 表已创建）
- ✓ `.env` 文件已配置（Supabase URL 和密钥）
- ✓ 企业微信 Webhook 已配置（可选）

### 2. 需要安装的工具

- **Supabase CLI** - 用于部署 Edge Function

---

## 🚀 部署方式

### 方式 1: 使用 Supabase CLI（推荐）

#### 步骤 1: 安装 Supabase CLI

如果还没有安装，使用以下方法之一：

**使用 Scoop（推荐）**：
```powershell
scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
scoop install supabase
```

**使用 Chocolatey**：
```powershell
choco install supabase
```

**手动下载**：
访问 https://github.com/supabase/cli/releases

#### 步骤 2: 登录 Supabase

```powershell
supabase login
```

这会打开浏览器，要求你授权 CLI 访问你的 Supabase 账号。

#### 步骤 3: 链接项目

```powershell
# 在项目根目录执行
supabase link --project-ref YOUR_PROJECT_ID
```

将 `YOUR_PROJECT_ID` 替换为你的项目 ID。

**如何获取 Project ID**：
- 从 Supabase URL 中提取：`https://YOUR_PROJECT_ID.supabase.co`
- 或从 Dashboard URL 中提取：`https://app.supabase.com/project/YOUR_PROJECT_ID`

**示例**：
```powershell
supabase link --project-ref abcdefghijklmnop
```

#### 步骤 4: 配置 Secrets

在部署前，需要配置 Edge Function 使用的环境变量：

```powershell
# 企业微信 Webhook（必需，如果要测试通知功能）
supabase secrets set WECOM_WEBHOOK_URL=你的webhook地址

# 飞书配置（可选）
supabase secrets set FEISHU_APP_ID=你的app_id
supabase secrets set FEISHU_APP_SECRET=你的app_secret
supabase secrets set FEISHU_BITABLE_ID=你的bitable_id
supabase secrets set FEISHU_TABLE_ID=你的table_id
```

**注意**：
- `SUPABASE_URL` 和 `SUPABASE_SERVICE_ROLE_KEY` 会自动注入，不需要手动设置
- 如果暂时不配置飞书，Edge Function 仍然可以正常工作（只是飞书同步会失败）

#### 步骤 5: 部署 Edge Function

```powershell
supabase functions deploy submit-assessment
```

等待部署完成，应该看到类似输出：
```
Deploying Function submit-assessment...
Function URL: https://YOUR_PROJECT_ID.supabase.co/functions/v1/submit-assessment
Deployed successfully!
```

#### 步骤 6: 验证部署

```powershell
# 测试 Edge Function
.\test-backend.ps1
```

选择任意测试场景，如果能成功发送请求，说明部署成功。

---

### 方式 2: 使用 Supabase Dashboard（手动上传）

如果无法使用 CLI，可以通过 Dashboard 手动上传：

#### 步骤 1: 准备代码

将以下文件打包：
- `supabase/functions/submit-assessment/index.ts`
- `supabase/functions/submit-assessment/persona.ts`
- `supabase/functions/submit-assessment/feishu.ts`
- `supabase/functions/submit-assessment/wecom.ts`

#### 步骤 2: 在 Dashboard 中创建 Function

1. 登录 Supabase Dashboard
2. 点击 **"Edge Functions"**
3. 点击 **"Create a new function"**
4. 输入名称：`submit-assessment`
5. 上传代码文件

**注意**：Dashboard 方式可能不支持多文件上传，推荐使用 CLI。

---

## 🔍 验证部署

### 方法 1: 使用测试脚本

```powershell
.\test-backend.ps1
```

选择测试场景，如果返回成功响应，说明部署正确。

### 方法 2: 使用 curl 测试

```powershell
$url = "https://YOUR_PROJECT_ID.supabase.co/functions/v1/submit-assessment"
$headers = @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer YOUR_ANON_KEY"
}
$body = @{
    wechat = "test_user"
    scores = @{
        R = 85
        E = 90
        L = 60
        F = 50
        A = 70
    }
    persona = "无情交易机器"
} | ConvertTo-Json

Invoke-WebRequest -Uri $url -Method POST -Headers $headers -Body $body
```

### 方法 3: 在 Dashboard 中查看

1. 登录 Supabase Dashboard
2. 点击 **"Edge Functions"**
3. 应该能看到 `submit-assessment` 函数
4. 点击函数名查看详情和日志

---

## 📊 Edge Function 结构

我们的 Edge Function 包含 4 个模块：

```
supabase/functions/submit-assessment/
├── index.ts      # 主入口：CORS、验证、数据库、协调
├── persona.ts    # 画像计算逻辑和配置数据
├── feishu.ts     # 飞书多维表格同步
└── wecom.ts      # 企业微信通知
```

### 功能流程

1. **接收请求** (index.ts)
   - 处理 CORS
   - 验证请求数据

2. **存储数据** (index.ts)
   - 插入到 assessments 表

3. **第三方集成** (index.ts 协调)
   - 同步到飞书 (feishu.ts)
   - 发送企业微信通知 (wecom.ts)

4. **返回响应** (index.ts)
   - 返回 report_id 和状态

---

## 🔧 配置 Secrets

### 查看已配置的 Secrets

```powershell
supabase secrets list
```

### 设置 Secret

```powershell
supabase secrets set KEY=value
```

### 删除 Secret

```powershell
supabase secrets unset KEY
```

### 必需的 Secrets

| Secret | 说明 | 必需 |
|--------|------|------|
| WECOM_WEBHOOK_URL | 企业微信 Webhook | 推荐 |
| FEISHU_APP_ID | 飞书 App ID | 可选 |
| FEISHU_APP_SECRET | 飞书 App Secret | 可选 |
| FEISHU_BITABLE_ID | 飞书多维表格 ID | 可选 |
| FEISHU_TABLE_ID | 飞书表格 ID | 可选 |

**注意**：
- 如果不配置飞书，系统仍然可以正常工作
- 企业微信通知建议配置，用于实时通知销售团队

---

## 📝 查看日志

### 实时日志

```powershell
supabase functions logs submit-assessment --follow
```

### 最近的日志

```powershell
supabase functions logs submit-assessment
```

### 在 Dashboard 中查看

1. 登录 Supabase Dashboard
2. 点击 **"Edge Functions"**
3. 点击 `submit-assessment`
4. 点击 **"Logs"** 标签

---

## ⚠️ 常见问题

### Q: 部署时提示 "not logged in"？

A: 需要先登录：
```powershell
supabase login
```

### Q: 部署时提示 "project not linked"？

A: 需要先链接项目：
```powershell
supabase link --project-ref YOUR_PROJECT_ID
```

### Q: 如何获取 Project ID？

A: 从 Supabase URL 中提取：
- Project URL: `https://abcdefghijklmnop.supabase.co`
- Project ID: `abcdefghijklmnop`

或从 Dashboard URL：
- Dashboard URL: `https://app.supabase.com/project/abcdefghijklmnop`
- Project ID: `abcdefghijklmnop`

### Q: 部署后仍然返回 404？

A: 检查：
1. Function 名称是否正确（必须是 `submit-assessment`）
2. Supabase URL 是否正确
3. 等待几秒钟，部署可能需要时间生效
4. 查看 Edge Functions 列表确认已部署

### Q: 如何重新部署？

A: 直接再次运行部署命令：
```powershell
supabase functions deploy submit-assessment
```

### Q: 可以本地测试 Edge Function 吗？

A: 可以，使用：
```powershell
supabase functions serve submit-assessment
```

然后访问 `http://localhost:54321/functions/v1/submit-assessment`

### Q: 部署失败，提示权限错误？

A: 确保：
1. 已登录 Supabase CLI
2. 有项目的部署权限
3. 项目 ID 正确

---

## 🧪 测试部署

### 完整测试流程

1. **部署 Edge Function**
   ```powershell
   supabase functions deploy submit-assessment
   ```

2. **配置 Secrets**
   ```powershell
   supabase secrets set WECOM_WEBHOOK_URL=你的webhook地址
   ```

3. **运行测试**
   ```powershell
   .\test-backend.ps1
   ```

4. **查看结果**
   - 检查测试脚本输出
   - 查看 Supabase Dashboard > Table Editor > assessments
   - 查看企业微信群是否收到通知

---

## 📚 相关文档

- [Supabase Edge Functions 文档](https://supabase.com/docs/guides/functions)
- [Deno 文档](https://deno.land/manual)
- [部署指南](./DEPLOYMENT.md)
- [后端测试指南](./BACKEND_TEST.md)

---

## 🎯 快速部署清单

- [ ] 安装 Supabase CLI
- [ ] 登录 Supabase (`supabase login`)
- [ ] 链接项目 (`supabase link --project-ref YOUR_ID`)
- [ ] 配置 Secrets (`supabase secrets set ...`)
- [ ] 部署 Function (`supabase functions deploy submit-assessment`)
- [ ] 运行测试 (`.\test-backend.ps1`)
- [ ] 验证数据已插入数据库
- [ ] 验证企业微信收到通知

---

## 💡 下一步

Edge Function 部署成功后：

1. **配置前端**
   - 编辑 `交易员性格能力评估（Trader DNA）/Front/config.js`
   - 填入 Supabase URL 和 Anon Key

2. **测试完整流程**
   - 启动前端：`.\start-frontend.ps1`
   - 完成一次测评
   - 检查数据库和企业微信通知

3. **部署到生产环境**
   - 查看 `DEPLOYMENT.md`

祝部署顺利！🚀
