# Supabase 数据库部署指南

本指南帮助你在 Supabase 中部署 Trader DNA 测评系统的数据库表。

## 📋 部署内容

将创建以下数据库对象：

- ✓ `assessments` 表 - 存储测评记录
- ✓ 4 个索引 - 优化查询性能
- ✓ Row Level Security (RLS) 策略 - 数据安全
- ✓ 自动更新时间戳触发器

---

## 🚀 部署方式

### 方式 1: 使用 Supabase Dashboard（推荐，最简单）

#### 步骤 1: 登录 Supabase Dashboard

1. 访问 [https://app.supabase.com](https://app.supabase.com)
2. 登录你的账号
3. 选择你的项目

#### 步骤 2: 打开 SQL Editor

1. 在左侧边栏，点击 **"SQL Editor"** 图标（看起来像 `</>`）
2. 或者点击 **"Database"** → **"SQL Editor"**

#### 步骤 3: 创建新查询

1. 点击 **"New query"** 或 **"+ New Query"** 按钮
2. 会打开一个空白的 SQL 编辑器

#### 步骤 4: 复制 Migration 脚本

1. 打开项目中的文件：`supabase/migrations/001_create_assessments_table.sql`
2. 复制全部内容（Ctrl+A, Ctrl+C）
3. 粘贴到 Supabase SQL Editor 中（Ctrl+V）

#### 步骤 5: 执行脚本

1. 点击右下角的 **"Run"** 按钮（或按 Ctrl+Enter）
2. 等待执行完成（通常几秒钟）
3. 如果成功，会显示 "Success. No rows returned"

#### 步骤 6: 验证部署

1. 在左侧边栏，点击 **"Table Editor"**
2. 应该能看到 `assessments` 表
3. 点击表名，查看表结构

---

### 方式 2: 使用 Supabase CLI（需要安装 CLI）

#### 前置条件

1. 安装 Supabase CLI（参考 `LOCAL_DEBUG.md`）
2. 配置 `.env` 文件

#### 步骤 1: 链接项目

```powershell
# 在项目根目录执行
supabase link --project-ref YOUR_PROJECT_ID
```

将 `YOUR_PROJECT_ID` 替换为你的项目 ID（从 URL 中获取）。

#### 步骤 2: 推送 Migration

```powershell
supabase db push
```

这会自动执行 `supabase/migrations/` 目录下的所有 SQL 文件。

#### 步骤 3: 验证

```powershell
supabase db diff
```

如果没有输出，说明数据库已同步。

---

## 📊 数据库表结构

### assessments 表

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| id | UUID | 主键 | PRIMARY KEY, 自动生成 |
| report_id | VARCHAR(50) | 报告唯一标识 | UNIQUE, NOT NULL |
| wechat | VARCHAR(50) | 用户微信号 | NOT NULL |
| scores_r | INTEGER | 风险耐受度 (0-100) | NOT NULL, CHECK |
| scores_e | INTEGER | 执行力 (0-100) | NOT NULL, CHECK |
| scores_l | INTEGER | 逻辑深度 (0-100) | NOT NULL, CHECK |
| scores_f | INTEGER | 专注力 (0-100) | NOT NULL, CHECK |
| scores_a | INTEGER | 心态韧性 (0-100) | NOT NULL, CHECK |
| persona | VARCHAR(50) | 画像类型 | NOT NULL |
| radar_image | TEXT | 雷达图 (Base64) | 可选 |
| profile_answers | JSONB | 前置题答案 | 可选 |
| feishu_synced | BOOLEAN | 飞书同步状态 | DEFAULT FALSE |
| wecom_notified | BOOLEAN | 企业微信通知状态 | DEFAULT FALSE |
| created_at | TIMESTAMPTZ | 创建时间 | DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | 更新时间 | 自动更新 |

### 索引

- `idx_assessments_wechat` - 按微信号查询
- `idx_assessments_created_at` - 按创建时间排序
- `idx_assessments_persona` - 按画像类型筛选
- `idx_assessments_report_id` - 按报告 ID 查询

### RLS 策略

- 允许 Edge Function 插入数据
- 允许通过 report_id 读取数据
- 允许更新同步状态

---

## 🔍 验证部署

### 方法 1: 在 Table Editor 中查看

1. 登录 Supabase Dashboard
2. 点击 **"Table Editor"**
3. 查看 `assessments` 表
4. 点击表名，查看字段和索引

### 方法 2: 使用 SQL 查询

在 SQL Editor 中执行：

```sql
-- 查看表结构
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'assessments'
ORDER BY ordinal_position;

-- 查看索引
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'assessments';

-- 查看 RLS 策略
SELECT policyname, cmd, qual
FROM pg_policies
WHERE tablename = 'assessments';
```

### 方法 3: 插入测试数据

在 SQL Editor 中执行：

```sql
-- 插入测试记录
INSERT INTO assessments (
    report_id,
    wechat,
    scores_r,
    scores_e,
    scores_l,
    scores_f,
    scores_a,
    persona
) VALUES (
    'RPT-TEST-001',
    'test_user',
    85,
    90,
    60,
    50,
    70,
    '无情交易机器'
);

-- 查询测试记录
SELECT * FROM assessments WHERE report_id = 'RPT-TEST-001';

-- 删除测试记录
DELETE FROM assessments WHERE report_id = 'RPT-TEST-001';
```

---

## 📸 界面截图位置参考

### SQL Editor 位置

```
左侧边栏
├─ Home
├─ Table Editor
├─ SQL Editor  ← 点击这里
├─ Database
└─ ...
```

### 执行 SQL 的界面

```
┌─────────────────────────────────────────┐
│ SQL Editor                              │
├─────────────────────────────────────────┤
│ [New query] [Templates] [History]      │
├─────────────────────────────────────────┤
│                                         │
│ -- 在这里粘贴 SQL 脚本                   │
│ CREATE TABLE assessments (              │
│   ...                                   │
│ );                                      │
│                                         │
├─────────────────────────────────────────┤
│                          [Run] [Format] │
└─────────────────────────────────────────┘
```

### Table Editor 位置

```
左侧边栏
├─ Home
├─ Table Editor  ← 点击这里查看表
│   └─ assessments  ← 部署成功后会出现
├─ SQL Editor
└─ ...
```

---

## ⚠️ 常见问题

### Q: 执行 SQL 时报错 "relation already exists"？

A: 说明表已经存在。可以：
1. 删除现有表：`DROP TABLE IF EXISTS assessments CASCADE;`
2. 然后重新执行 migration 脚本

### Q: 如何删除表重新部署？

A: 在 SQL Editor 中执行：

```sql
-- 删除表（会同时删除索引、触发器等）
DROP TABLE IF EXISTS assessments CASCADE;

-- 删除触发器函数
DROP FUNCTION IF EXISTS update_updated_at_column CASCADE;

-- 然后重新执行 migration 脚本
```

### Q: 执行后看不到表？

A: 检查：
1. SQL 是否执行成功（查看执行结果）
2. 刷新 Table Editor 页面
3. 确认在正确的项目中

### Q: RLS 策略是什么？

A: Row Level Security（行级安全）是 PostgreSQL 的安全功能，用于控制谁可以访问哪些数据。我们的配置允许：
- Edge Function 可以插入数据
- 任何人可以通过 report_id 读取数据
- 可以更新同步状态

### Q: 为什么需要索引？

A: 索引可以大幅提升查询性能。我们创建的索引用于：
- 按微信号查询用户的所有测评
- 按时间排序显示最新测评
- 按画像类型统计分析
- 通过报告 ID 快速查找

### Q: 如何修改表结构？

A: 
1. 创建新的 migration 文件（例如：`002_alter_table.sql`）
2. 在 SQL Editor 中执行
3. 或使用 `supabase db push`

**示例**：添加新字段
```sql
ALTER TABLE assessments
ADD COLUMN new_field VARCHAR(100);
```

---

## 🧪 测试数据库连接

部署完成后，可以测试 API 是否能正常访问数据库：

```powershell
# 运行后端测试
.\test-backend.ps1
```

选择任意测试场景，如果能成功插入数据，说明数据库配置正确。

---

## 📚 相关文档

- [Supabase 数据库文档](https://supabase.com/docs/guides/database)
- [PostgreSQL 官方文档](https://www.postgresql.org/docs/)
- [Row Level Security 说明](https://supabase.com/docs/guides/auth/row-level-security)
- [Migration 文件](./supabase/migrations/001_create_assessments_table.sql)

---

## 🎯 下一步

数据库部署完成后：

1. **部署 Edge Function**
   ```bash
   supabase functions deploy submit-assessment
   ```

2. **配置 Secrets**
   ```bash
   supabase secrets set FEISHU_APP_ID=your-app-id
   supabase secrets set WECOM_WEBHOOK_URL=your-webhook-url
   ```

3. **测试完整 API**
   ```powershell
   .\test-backend.ps1
   ```

4. **配置前端**
   - 编辑 `交易员性格能力评估（Trader DNA）/Front/config.js`
   - 填入 Supabase URL 和 Anon Key

---

## 💡 快速部署清单

- [ ] 登录 Supabase Dashboard
- [ ] 打开 SQL Editor
- [ ] 复制 migration 脚本
- [ ] 执行脚本
- [ ] 在 Table Editor 中验证表已创建
- [ ] 运行测试验证连接

完成这些步骤后，数据库就部署好了！🎉
