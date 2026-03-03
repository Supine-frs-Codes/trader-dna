# 德湃交易员 DNA 测评系统 — 部署指南

## 前置条件

- [Supabase](https://supabase.com) 账号
- [GitHub](https://github.com) 仓库（用于 GitHub Pages 部署）
- 飞书开放平台应用（用于多维表格同步）
- 企业微信群机器人 Webhook（用于通知）
- Supabase CLI（`npm i -g supabase`）

---

## 1. 创建 Supabase 项目

1. 登录 [Supabase Dashboard](https://app.supabase.com)，点击 **New Project**。
2. 填写项目名称、数据库密码，选择区域（推荐 `Southeast Asia (Singapore)`）。
3. 等待项目创建完成后，在 **Settings → API** 页面记录：
   - `Project URL` → 对应 `SUPABASE_URL`
   - `anon public` key → 对应 `SUPABASE_ANON_KEY`
   - `service_role` key → 对应 `SUPABASE_SERVICE_ROLE_KEY`

## 2. 创建数据库表

在 Supabase Dashboard 的 **SQL Editor** 中执行迁移脚本：

```sql
-- 将 supabase/migrations/001_create_assessments_table.sql 的内容粘贴到 SQL Editor 并执行
```

或者使用 Supabase CLI：

```bash
supabase link --project-ref your-project-ref
supabase db push
```

执行完成后，在 **Table Editor** 中确认 `assessments` 表已创建，包含所有字段和索引。

## 3. 部署 Edge Function

### 3.1 配置 Secrets

在项目根目录执行以下命令，将敏感配置写入 Supabase Secrets：

```bash
supabase secrets set FEISHU_APP_ID=your-feishu-app-id
supabase secrets set FEISHU_APP_SECRET=your-feishu-app-secret
supabase secrets set FEISHU_BITABLE_ID=your-bitable-app-token
supabase secrets set FEISHU_TABLE_ID=your-table-id
supabase secrets set WECOM_WEBHOOK_URL=https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=your-key
```

> `SUPABASE_URL` 和 `SUPABASE_SERVICE_ROLE_KEY` 由 Supabase 自动注入到 Edge Function 运行时，无需手动设置。

### 3.2 部署函数

```bash
supabase functions deploy submit-assessment
```

部署成功后，Edge Function 端点为：

```
https://<your-project>.supabase.co/functions/v1/submit-assessment
```

### 3.3 验证

使用 curl 发送测试请求：

```bash
curl -X POST \
  https://<your-project>.supabase.co/functions/v1/submit-assessment \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <SUPABASE_ANON_KEY>" \
  -d '{
    "wechat": "test_user",
    "scores": { "R": 70, "E": 85, "L": 60, "F": 50, "A": 65 },
    "persona": "无情交易机器"
  }'
```

预期返回：

```json
{ "success": true, "reportId": "...", "message": "测评数据已提交成功" }
```

## 4. 部署前端到 GitHub Pages

### 4.1 配置前端

编辑 `交易员性格能力评估（Trader DNA）/Front/config.js`，将占位符替换为实际值：

```js
const APP_CONFIG = {
  supabaseUrl: 'https://<your-project>.supabase.co',
  supabaseAnonKey: '<your-anon-key>',
  // ...
};
```

### 4.2 GitHub Pages 设置

1. 进入 GitHub 仓库 **Settings → Pages**。
2. **Source** 选择 **GitHub Actions**。
3. 在 **Settings → Secrets and variables → Actions** 中添加：
   - `SUPABASE_URL` — Supabase 项目 URL
   - `SUPABASE_ANON_KEY` — Supabase 匿名密钥

### 4.3 触发部署

推送代码到 `main` 分支即可自动触发部署：

```bash
git add .
git commit -m "deploy: update frontend config"
git push origin main
```

也可以在 GitHub Actions 页面手动触发 **Deploy Frontend to GitHub Pages** 工作流。

## 5. 配置飞书多维表格

1. 登录 [飞书开放平台](https://open.feishu.cn)，创建企业自建应用。
2. 在应用权限中添加 **多维表格** 相关权限（`bitable:app`）。
3. 创建多维表格，添加以下字段：
   | 字段名 | 类型 |
   |--------|------|
   | 微信号 | 文本 |
   | 画像类型 | 文本 |
   | 风险分数 | 数字 |
   | 执行分数 | 数字 |
   | 逻辑分数 | 数字 |
   | 专注分数 | 数字 |
   | 心态分数 | 数字 |
   | 核心痛点 | 文本 |
   | 测评时间 | 日期 |
   | 报告ID | 文本 |
4. 从多维表格 URL 中获取 `app_token` 和 `table_id`。

## 6. 配置企业微信机器人

1. 在企业微信群聊中添加群机器人。
2. 复制 Webhook URL，格式为：
   ```
   https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=xxxxxxxx
   ```
3. 将该 URL 配置到 Supabase Secrets 的 `WECOM_WEBHOOK_URL` 中。

## 环境变量速查

| 变量名 | 用途 | 存放位置 |
|--------|------|----------|
| `SUPABASE_URL` | Supabase 项目 URL | 前端 config.js / GitHub Secrets |
| `SUPABASE_ANON_KEY` | Supabase 匿名密钥 | 前端 config.js / GitHub Secrets |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase 服务端密钥 | Supabase 自动注入 |
| `FEISHU_APP_ID` | 飞书应用 ID | Supabase Secrets |
| `FEISHU_APP_SECRET` | 飞书应用密钥 | Supabase Secrets |
| `FEISHU_BITABLE_ID` | 飞书多维表格 App Token | Supabase Secrets |
| `FEISHU_TABLE_ID` | 飞书多维表格 Table ID | Supabase Secrets |
| `WECOM_WEBHOOK_URL` | 企业微信 Webhook URL | Supabase Secrets |
