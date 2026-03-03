# 本地调试指南

本指南帮助你在本地环境中调试 Trader DNA 测评系统的前端和后端。

## 📋 前置准备

### 1. 安装必要工具

- **Node.js** (v18+): [下载地址](https://nodejs.org/)
- **Supabase CLI** (可选，仅本地开发需要):
  
  Windows 推荐使用 Scoop:
  ```powershell
  scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
  scoop install supabase
  ```
  
  或使用 Chocolatey:
  ```powershell
  choco install supabase
  ```
  
  更多安装方式: https://github.com/supabase/cli#install-the-cli

- **Git**: [下载地址](https://git-scm.com/)

> 注意: 如果只调试前端，不需要安装 Supabase CLI

### 2. 验证安装

```bash
node --version
npm --version
supabase --version
```

---

## 🚀 快速开始

### 方式 A: 仅调试前端（推荐，最简单）

```powershell
# 直接启动前端服务器
.\start-frontend.ps1
```

这会启动前端在 http://localhost:8080，你可以：
- 查看和测试前端界面
- 使用远程 Supabase 后端（需要配置 config.js）
- 不需要安装 Supabase CLI 或 Docker

### 方式 B: 完整本地开发环境（需要 Docker）

如果需要本地运行 Supabase 后端：

### 方式 B: 完整本地开发环境（需要 Docker）

如果需要本地运行 Supabase 后端：

### 步骤 1: 安装后端依赖

```bash
cd supabase
npm install
```

### 步骤 2: 配置环境变量

编辑项目根目录的 `.env` 文件，填入你的 Supabase 项目配置：

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

如果需要测试飞书和企业微信集成，也填入相应配置。

### 步骤 3: 启动本地 Supabase

```bash
# 在项目根目录执行
supabase start
```

这会启动本地 Supabase 实例，包括：
- PostgreSQL 数据库
- Edge Functions 运行时
- Studio UI (http://localhost:54323)

### 步骤 4: 推送数据库迁移

```bash
supabase db push
```

---

## 🧪 后端调试

### 运行测试

```bash
cd supabase
npm test
```

测试覆盖：
- `persona.test.ts` - 画像计算逻辑（属性测试）
- `validation.test.ts` - 请求验证逻辑
- `schema.test.ts` - 数据库 schema 验证
- `wecom.test.ts` - 企业微信消息构建
- `api-response.test.ts` - API 响应格式
- `round-trip.test.ts` - 端到端集成测试

### 本地运行 Edge Function

```bash
# 启动本地函数服务
supabase functions serve submit-assessment
```

函数会运行在 `http://localhost:54321/functions/v1/submit-assessment`

### 测试 Edge Function

使用 curl 或 Postman 发送请求：

```bash
curl -X POST http://localhost:54321/functions/v1/submit-assessment \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ANON_KEY" \
  -d '{
    "wechat": "test_user",
    "scores": { "R": 70, "E": 85, "L": 60, "F": 50, "A": 65 },
    "persona": "无情交易机器"
  }'
```

### 查看函数日志

```bash
supabase functions logs submit-assessment
```

---

## 🎨 前端调试

### 方式 1: 使用本地服务器（推荐）

```bash
# 在项目根目录启动简单的 HTTP 服务器
npx http-server "交易员性格能力评估（Trader DNA）/Front" -p 8080 -o
```

浏览器会自动打开 `http://localhost:8080`

### 方式 2: 使用 VS Code Live Server

1. 安装 VS Code 扩展 "Live Server"
2. 右键点击 `assessment.html`
3. 选择 "Open with Live Server"

### 配置前端连接本地后端

编辑 `交易员性格能力评估（Trader DNA）/Front/config.js`：

```javascript
const APP_CONFIG = {
  // 使用本地 Supabase
  supabaseUrl: 'http://localhost:54321',
  supabaseAnonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0',
  
  get apiEndpoint() {
    return `${this.supabaseUrl}/functions/v1/submit-assessment`;
  },
};
```

> 注意：上面的 `supabaseAnonKey` 是本地 Supabase 的默认密钥

### 浏览器开发者工具

打开浏览器开发者工具（F12）查看：
- **Console**: JavaScript 错误和日志
- **Network**: API 请求和响应
- **Application**: LocalStorage 数据

---

## 🔍 常见调试场景

### 1. 测试画像计算逻辑

直接在浏览器 Console 中测试：

```javascript
// 打开 assessment.html，在 Console 中执行
const scores = { R: 85, E: 90, L: 60, F: 50, A: 70 };
const persona = calculatePersona(scores);
console.log('计算结果:', persona);
```

### 2. 测试 API 提交

在 `assessment.html` 页面完成问卷后，查看 Network 面板：
- 请求 URL 是否正确
- 请求 payload 格式是否正确
- 响应状态码和内容

### 3. 调试飞书集成

在 Edge Function 中添加日志：

```typescript
// supabase/functions/submit-assessment/feishu.ts
console.log('[Feishu] 准备同步数据:', record);
```

然后查看函数日志：
```bash
supabase functions logs submit-assessment --follow
```

### 4. 调试企业微信通知

测试 WeCom 消息构建：

```bash
cd supabase
npm test -- wecom.test.ts
```

---

## 📊 数据库调试

### 查看本地数据库

访问 Supabase Studio: http://localhost:54323

或使用 SQL 查询：

```bash
supabase db psql
```

```sql
-- 查看所有测评记录
SELECT * FROM assessments ORDER BY created_at DESC LIMIT 10;

-- 按画像类型统计
SELECT persona, COUNT(*) FROM assessments GROUP BY persona;
```

---

## 🛠️ 常用命令速查

```powershell
# 前端快速启动（推荐）
.\start-frontend.ps1

# 或手动启动前端
npx http-server "交易员性格能力评估（Trader DNA）/Front" -p 8080

# 后端测试
cd supabase
npm install              # 安装依赖
npm test                 # 运行测试
npm run test:watch       # 监听模式运行测试

# Supabase（需要先安装 CLI 和 Docker）
supabase start           # 启动本地实例
supabase stop            # 停止本地实例
supabase status          # 查看状态
supabase db reset        # 重置数据库
supabase functions serve # 启动函数服务
supabase functions logs  # 查看函数日志
```

---

## ⚠️ 常见问题

### Q: Supabase CLI 安装失败
A: Supabase CLI 不支持 `npm install -g`，请使用官方安装方式：
- Windows: 使用 Scoop 或 Chocolatey
- 详见: https://github.com/supabase/cli#install-the-cli

### Q: 我只想调试前端，需要安装 Supabase CLI 吗？
A: 不需要！直接运行 `.\start-frontend.ps1`，配置 `config.js` 连接到远程 Supabase 即可。

### Q: Edge Function 无法连接数据库
A: 确保 `supabase start` 已成功运行，检查 `supabase status` 输出

### Q: 前端无法调用 API
A: 检查：
1. CORS 配置是否正确
2. `config.js` 中的 URL 是否正确
3. 浏览器 Console 是否有错误信息

### Q: 测试失败
A: 确保依赖已安装：
```bash
cd supabase
rm -rf node_modules package-lock.json
npm install
```

---

## 📚 相关文档

- [Supabase 本地开发文档](https://supabase.com/docs/guides/cli/local-development)
- [Supabase Edge Functions 文档](https://supabase.com/docs/guides/functions)
- [Vitest 文档](https://vitest.dev/)
- [项目部署指南](./DEPLOYMENT.md)

---

## 💡 调试技巧

1. **使用 console.log**: 在关键位置添加日志输出
2. **使用断点**: 在浏览器开发者工具中设置断点
3. **查看 Network**: 检查所有 HTTP 请求和响应
4. **运行单个测试**: `npm test -- persona.test.ts`
5. **使用 Supabase Studio**: 可视化查看数据库和日志
