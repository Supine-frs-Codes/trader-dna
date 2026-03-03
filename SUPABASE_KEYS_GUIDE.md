# Supabase 密钥获取指南

本指南帮助你获取 Supabase 项目的 URL 和密钥（Anon Key 和 Service Role Key）。

## 📋 需要获取的信息

| 配置项 | 说明 | 用途 |
|--------|------|------|
| Project URL | 项目访问地址 | API 端点 |
| Anon Key | 匿名公开密钥 | 前端客户端使用 |
| Service Role Key | 服务端密钥 | 后端 Edge Function 使用 |

---

## 🚀 获取步骤

### 步骤 1: 登录 Supabase Dashboard

1. 访问 [https://app.supabase.com](https://app.supabase.com)
2. 使用你的账号登录
3. 如果还没有账号，点击 "Sign Up" 注册

### 步骤 2: 选择或创建项目

#### 如果已有项目：
- 在 Dashboard 首页，点击你的项目名称

#### 如果需要创建新项目：
1. 点击 "New Project" 或 "Create a new project"
2. 填写项目信息：
   - **Name**: 项目名称（例如：trader-dna）
   - **Database Password**: 数据库密码（请记住这个密码）
   - **Region**: 选择区域（推荐：Southeast Asia (Singapore) 或 Northeast Asia (Tokyo)）
3. 点击 "Create new project"
4. 等待项目创建完成（通常需要 1-2 分钟）

### 步骤 3: 进入 API Settings 页面

在项目 Dashboard 中：

1. 点击左侧边栏的 **"Settings"**（齿轮图标）
2. 在 Settings 菜单中，点击 **"API"**

或者直接访问：
```
https://app.supabase.com/project/YOUR_PROJECT_ID/settings/api
```

### 步骤 4: 复制所需信息

在 API Settings 页面，你会看到以下信息：

#### 1. Project URL
```
位置: Configuration → Project URL
格式: https://xxxxxxxxxxxxx.supabase.co
```

**示例**：
```
https://abcdefghijklmnop.supabase.co
```

#### 2. Anon Key (匿名公开密钥)
```
位置: Project API keys → anon public
格式: 一个很长的字符串（通常以 eyJ 开头）
```

**示例**：
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYzOTU4MjQwMCwiZXhwIjoxOTU1MTU4NDAwfQ.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

**特点**：
- 很长（通常 200+ 字符）
- 以 `eyJ` 开头
- 包含多个点号（.）分隔

#### 3. Service Role Key (服务端密钥)
```
位置: Project API keys → service_role secret
格式: 一个很长的字符串（通常以 eyJ 开头）
```

**⚠️ 重要提示**：
- 这个密钥有完全的数据库访问权限
- **绝对不要**在前端代码中使用
- **绝对不要**提交到 git 仓库
- **绝对不要**公开分享

**示例**：
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoic2VydmljZV9yb2xlIiwiaWF0IjoxNjM5NTgyNDAwLCJleHAiOjE5NTUxNTg0MDB9.yyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyy
```

---

## 📸 界面截图位置参考

### API Settings 页面布局

```
┌─────────────────────────────────────────┐
│ Settings > API                          │
├─────────────────────────────────────────┤
│                                         │
│ Configuration                           │
│ ├─ Project URL                          │
│ │  https://xxxxx.supabase.co           │
│ │  [Copy]                              │
│ │                                       │
│ └─ GraphQL URL                          │
│    ...                                  │
│                                         │
│ Project API keys                        │
│ ├─ anon public                          │
│ │  eyJhbGci...                         │
│ │  [Copy] [Reveal]                     │
│ │                                       │
│ └─ service_role secret                  │
│    eyJhbGci...                         │
│    [Copy] [Reveal]                     │
│                                         │
└─────────────────────────────────────────┘
```

**提示**：
- 密钥默认是隐藏的，点击 "Reveal" 按钮显示
- 点击 "Copy" 按钮可以直接复制

---

## 🔧 配置到项目

### 方式 1: 使用配置向导（推荐）

```powershell
.\setup-backend.ps1
```

按照提示输入：
1. Project Reference ID（从 URL 中获取）
2. Anon Key（匿名公开密钥）
3. Service Role Key（服务端密钥）

### 方式 2: 手动编辑 .env 文件

编辑项目根目录的 `.env` 文件：

```env
# Supabase 项目 URL
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co

# Supabase 匿名密钥 (anon public key)
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTYzOTU4MjQwMCwiZXhwIjoxOTU1MTU4NDAwfQ.xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx

# Supabase Service Role 密钥 (service_role secret)
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoic2VydmljZV9yb2xlIiwiaWF0IjoxNjM5NTgyNDAwLCJleHAiOjE5NTUxNTg0MDB9.yyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyy
```

---

## 🔍 如何识别正确的密钥

### Project URL
- ✓ 以 `https://` 开头
- ✓ 包含 `.supabase.co` 域名
- ✓ 格式：`https://[project-id].supabase.co`

### Anon Key (匿名密钥)
- ✓ 以 `eyJ` 开头
- ✓ 很长（200+ 字符）
- ✓ 包含两个点号（.）分隔成三部分
- ✓ 在 API Settings 页面标记为 "anon public"

### Service Role Key (服务端密钥)
- ✓ 以 `eyJ` 开头
- ✓ 很长（200+ 字符）
- ✓ 包含两个点号（.）分隔成三部分
- ✓ 在 API Settings 页面标记为 "service_role secret"
- ⚠️ 比 Anon Key 权限更高

---

## 🎯 Project Reference ID

除了上述三个配置，有时还需要 Project Reference ID：

### 获取方式 1: 从 URL 中提取

当你在 Supabase Dashboard 中时，浏览器地址栏的 URL 格式为：
```
https://app.supabase.com/project/[PROJECT_REF_ID]/...
```

**示例**：
```
https://app.supabase.com/project/abcdefghijklmnop/settings/api
                                  ^^^^^^^^^^^^^^^^
                                  这就是 Project Reference ID
```

### 获取方式 2: 从 Project URL 中提取

Project URL 格式为：
```
https://[PROJECT_REF_ID].supabase.co
```

**示例**：
```
https://abcdefghijklmnop.supabase.co
       ^^^^^^^^^^^^^^^^
       这就是 Project Reference ID
```

---

## ⚠️ 安全注意事项

### Anon Key (匿名密钥)
- ✓ 可以在前端代码中使用
- ✓ 可以公开（但建议通过环境变量注入）
- ✓ 权限受 Row Level Security (RLS) 限制
- ⚠️ 不要用于需要管理员权限的操作

### Service Role Key (服务端密钥)
- ❌ **绝对不要**在前端代码中使用
- ❌ **绝对不要**提交到 git 仓库
- ❌ **绝对不要**公开分享
- ✓ 仅在后端 Edge Function 中使用
- ✓ 通过环境变量或 Secrets 管理
- ⚠️ 拥有完全的数据库访问权限

### 最佳实践

1. **使用环境变量**
   ```env
   # .env 文件（不要提交到 git）
   SUPABASE_SERVICE_ROLE_KEY=your-secret-key
   ```

2. **添加到 .gitignore**
   ```gitignore
   .env
   .env.local
   ```

3. **使用 Supabase Secrets**（生产环境）
   ```bash
   supabase secrets set SUPABASE_SERVICE_ROLE_KEY=your-secret-key
   ```

4. **定期轮换密钥**
   - 如果怀疑泄露，立即在 Dashboard 中重新生成

---

## 🧪 验证配置

配置完成后，运行测试验证：

```powershell
# 测试后端配置
.\test-backend.ps1

# 或运行单元测试
cd supabase
npm test
```

---

## ❓ 常见问题

### Q: 找不到 API Settings 页面？

A: 确保你已经：
1. 登录 Supabase Dashboard
2. 选择了正确的项目
3. 点击左侧的 "Settings" → "API"

### Q: 密钥显示为 ••••••••？

A: 点击密钥旁边的 "Reveal" 按钮显示完整密钥。

### Q: Anon Key 和 Service Role Key 有什么区别？

A: 
- **Anon Key**: 用于前端，权限受 RLS 限制，相对安全
- **Service Role Key**: 用于后端，拥有完全权限，必须保密

### Q: 可以在前端使用 Service Role Key 吗？

A: **绝对不可以！** Service Role Key 拥有完全的数据库访问权限，在前端使用会导致严重的安全问题。

### Q: 密钥泄露了怎么办？

A: 
1. 立即在 Supabase Dashboard 中重新生成密钥
2. 更新所有使用该密钥的地方
3. 检查是否有异常的数据库访问

### Q: 如何重新生成密钥？

A: 
1. 进入 Settings → API
2. 找到对应的密钥
3. 点击 "Generate new key" 或 "Regenerate"
4. 确认操作
5. 更新所有配置

---

## 📚 相关文档

- [Supabase 官方文档 - API Keys](https://supabase.com/docs/guides/api/api-keys)
- [Supabase 官方文档 - Row Level Security](https://supabase.com/docs/guides/auth/row-level-security)
- [项目配置向导](./setup-backend.ps1)
- [后端测试指南](./BACKEND_TEST.md)

---

## 🎯 下一步

获取密钥后：

1. **配置到项目**
   ```powershell
   .\setup-backend.ps1
   ```

2. **部署数据库**
   - 在 Supabase Dashboard > SQL Editor 执行 migration
   - 或使用 `supabase db push`

3. **部署 Edge Function**
   ```bash
   supabase functions deploy submit-assessment
   ```

4. **测试 API**
   ```powershell
   .\test-backend.ps1
   ```

祝配置顺利！🚀
