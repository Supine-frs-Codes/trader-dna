# 后端测试指南

本指南帮助你测试 Trader DNA 后端 Edge Function 的各项功能。

## 📋 测试前准备

### 1. 确保 Supabase 项目已配置

你需要一个已部署的 Supabase 项目，包括：
- ✓ 数据库表已创建（运行过 migration）
- ✓ Edge Function 已部署
- ✓ 环境变量已配置

### 2. 配置 .env 文件

编辑项目根目录的 `.env` 文件：

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# 可选：如果要测试第三方集成
FEISHU_APP_ID=your-app-id
FEISHU_APP_SECRET=your-app-secret
FEISHU_BITABLE_ID=your-bitable-id
FEISHU_TABLE_ID=your-table-id
WECOM_WEBHOOK_URL=your-webhook-url
```

在 [Supabase Dashboard](https://app.supabase.com) > Settings > API 获取这些值。

---

## 🚀 快速开始

### 方式 1: 使用测试脚本（推荐）

```powershell
.\test-backend.ps1
```

这会启动交互式菜单，你可以选择：
- 测试 5 种画像类型的计算
- 测试无效请求处理
- 测试边界值情况
- 运行所有测试
- 运行单元测试

### 方式 2: 手动使用 curl

```powershell
$url = "https://your-project.supabase.co/functions/v1/submit-assessment"
$headers = @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer your-anon-key"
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

### 方式 3: 运行单元测试

```powershell
cd supabase
npm test
```

---

## 🧪 测试场景

### 1. 画像类型计算测试

测试 5 种画像类型的判定逻辑：

#### 无情交易机器 (E ≥ 80 && R ≥ 70)
```json
{
  "wechat": "test_machine",
  "scores": { "R": 85, "E": 90, "L": 60, "F": 50, "A": 70 },
  "persona": "无情交易机器"
}
```

#### 交易理论大师 (L ≥ 80 && E < 30)
```json
{
  "wechat": "test_master",
  "scores": { "R": 50, "E": 25, "L": 85, "F": 60, "A": 40 },
  "persona": "交易理论大师"
}
```

#### 多巴胺枪手 (E < 0 || R < 30)
```json
{
  "wechat": "test_gunner",
  "scores": { "R": 20, "E": 40, "L": 30, "F": 25, "A": 30 },
  "persona": "多巴胺枪手"
}
```

#### 无效努力老黄牛 (F ≥ 85 && L ≥ 70)
```json
{
  "wechat": "test_ox",
  "scores": { "R": 50, "E": 40, "L": 75, "F": 90, "A": 45 },
  "persona": "无效努力老黄牛"
}
```

#### 交易小白·潜力股 (默认)
```json
{
  "wechat": "test_newbie",
  "scores": { "R": 50, "E": 50, "L": 50, "F": 50, "A": 50 },
  "persona": "交易小白·潜力股"
}
```

### 2. 数据验证测试

#### 缺少必填字段
```json
{
  "wechat": "test_invalid"
  // 缺少 scores 和 persona
}
```

预期响应：
```json
{
  "success": false,
  "reportId": "",
  "message": "数据验证失败",
  "errors": ["缺少必填字段: scores", "缺少必填字段: persona"]
}
```

#### 无效的分数类型
```json
{
  "wechat": "test_invalid",
  "scores": { "R": "not_a_number", "E": 90, "L": 60, "F": 50 },
  "persona": "无情交易机器"
}
```

### 3. 边界值测试

#### 极端高分
```json
{
  "wechat": "test_max",
  "scores": { "R": 100, "E": 100, "L": 100, "F": 100, "A": 100 },
  "persona": "无情交易机器"
}
```

#### 极端低分
```json
{
  "wechat": "test_min",
  "scores": { "R": 0, "E": -10, "L": 0, "F": 0, "A": 0 },
  "persona": "多巴胺枪手"
}
```

---

## 📊 验证测试结果

### 1. 检查 API 响应

成功响应示例：
```json
{
  "success": true,
  "reportId": "RPT-1709467890123-ABC123",
  "message": "测评数据已提交成功"
}
```

如果第三方集成失败（但数据已保存）：
```json
{
  "success": true,
  "reportId": "RPT-1709467890123-ABC123",
  "message": "测评数据已提交成功",
  "errors": ["飞书同步失败", "企业微信通知失败"]
}
```

### 2. 检查数据库

访问 [Supabase Dashboard](https://app.supabase.com) > Table Editor > assessments

验证：
- ✓ 记录已插入
- ✓ `report_id` 格式正确 (RPT-timestamp-random)
- ✓ 分数字段正确 (scores_r, scores_e, scores_l, scores_f, scores_a)
- ✓ `persona` 字段正确
- ✓ `created_at` 时间戳正确

### 3. 检查第三方集成

#### 飞书多维表格
- 登录飞书，打开配置的多维表格
- 检查是否有新记录
- 验证字段映射正确

#### 企业微信
- 检查企业微信群是否收到通知
- 验证消息格式和内容

---

## 🔍 调试技巧

### 查看 Edge Function 日志

在 Supabase Dashboard:
1. 进入 Edge Functions > submit-assessment
2. 点击 "Logs" 标签
3. 查看实时日志输出

或使用 CLI:
```powershell
supabase functions logs submit-assessment --follow
```

### 常见错误排查

#### 错误: "服务器配置错误"
- 检查 Edge Function 的环境变量是否配置
- 运行: `supabase secrets list`

#### 错误: "数据保存失败"
- 检查数据库表是否存在
- 检查 RLS 策略是否正确
- 查看数据库日志

#### 错误: "飞书同步失败"
- 检查飞书 App ID 和 Secret 是否正确
- 检查飞书应用权限
- 查看 Edge Function 日志中的详细错误

#### 错误: "企业微信通知失败"
- 检查 Webhook URL 是否正确
- 检查机器人是否被移除
- 测试 Webhook URL 是否可访问

---

## 🛠️ 单元测试

运行所有单元测试：
```powershell
cd supabase
npm test
```

运行特定测试文件：
```powershell
npm test -- persona.test.ts
```

监听模式（开发时使用）：
```powershell
npm run test:watch
```

### 测试覆盖

- `persona.test.ts` - 画像计算逻辑（属性测试）
- `validation.test.ts` - 请求验证逻辑
- `schema.test.ts` - 数据库 schema 验证
- `wecom.test.ts` - 企业微信消息构建
- `api-response.test.ts` - API 响应格式
- `round-trip.test.ts` - 端到端集成测试

---

## 📈 性能测试

### 并发测试

测试 Edge Function 的并发处理能力：

```powershell
# 使用 Apache Bench (需要安装)
ab -n 100 -c 10 -T "application/json" -H "Authorization: Bearer YOUR_KEY" -p test-data.json https://your-project.supabase.co/functions/v1/submit-assessment
```

### 响应时间监控

在 Supabase Dashboard > Edge Functions > Metrics 查看：
- 平均响应时间
- 错误率
- 调用次数

---

## ⚠️ 注意事项

1. **测试数据清理**: 测试会在数据库中创建真实记录，定期清理测试数据
2. **第三方配额**: 飞书和企业微信可能有 API 调用限制，避免过度测试
3. **成本控制**: Supabase 免费版有使用限制，注意监控用量
4. **敏感信息**: 不要在测试中使用真实用户的微信号

---

## 📚 相关文档

- [Edge Function 源码](./supabase/functions/submit-assessment/)
- [数据库 Schema](./supabase/migrations/001_create_assessments_table.sql)
- [部署指南](./DEPLOYMENT.md)
- [本地调试指南](./LOCAL_DEBUG.md)
