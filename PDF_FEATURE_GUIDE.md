# PDF 报告生成功能指南

## 功能概述

完成评估后，系统会自动：
1. 生成精美的 PDF 报告
2. 上传到 Supabase Storage
3. 通过企业微信发送下载链接

## 功能特性

### PDF 报告内容

- ✅ 德湃品牌设计（渐变背景、Logo 水印）
- ✅ 基本信息（姓名、微信号、报告编号、生成时间）
- ✅ 画像类型展示
- ✅ 五维能力评估（R、E、L、F、A）
- ✅ 核心痛点分析
- ✅ 系统优化建议
- ✅ 专业排版和配色

### 企业微信通知

- ✅ Markdown 格式消息
- ✅ 包含所有关键信息
- ✅ PDF 下载链接（点击即可下载）
- ✅ 紧急预警标识（针对高危画像）

## 部署步骤

### 1. 创建 Storage Bucket

参考 `STORAGE_SETUP_GUIDE.md` 完成以下步骤：

```bash
# 在 Supabase Dashboard 中创建 Bucket
名称: assessment-reports
类型: Private
```

### 2. 运行数据库迁移

```powershell
# 方式1: 使用 Supabase Dashboard
# 进入 SQL Editor，执行 supabase/migrations/002_add_pdf_fields.sql

# 方式2: 使用 CLI（如果已安装）
supabase db push
```

### 3. 配置 PDF 生成 API（可选，推荐生产环境使用）

**方案 A：使用 HTML PDF API（推荐）**

```powershell
# 1. 注册账号: https://htmlpdfapi.com/
# 2. 获取 API Key
# 3. 设置环境变量
supabase secrets set HTML_PDF_API_KEY=your_api_key_here
```

**方案 B：使用备用文本 PDF（默认，免费）**

不配置任何 API Key，系统会自动使用备用方案：
- ✅ 零配置，开箱即用
- ✅ 完全免费
- ✅ 支持中文
- ⚠️ 纯文本格式（无样式）

**测试阶段建议：** 使用方案 B（备用文本 PDF）快速验证功能
**生产环境建议：** 使用方案 A（HTML PDF API）提供专业体验

### 4. 部署更新的 Edge Function

```powershell
# 部署所有文件
supabase functions deploy submit-assessment
```

确保部署了以下文件：
- `index.ts` (主函数)
- `persona.ts` (画像计算)
- `feishu.ts` (飞书同步)
- `wecom.ts` (企业微信通知，已更新)
- `pdf.ts` (PDF 生成，新增)

### 5. 验证部署

```powershell
# 查看 Edge Function 日志
# 在 Supabase Dashboard > Edge Functions > submit-assessment > Logs
```

## 测试流程

### 完整测试

1. **启动前端**
   ```powershell
   .\start-frontend-local.ps1
   ```

2. **访问个人信息页**
   ```
   http://localhost:8000/personal-info.html
   ```

3. **填写信息**
   - 姓名：测试用户
   - 微信号：test123

4. **完成评估**
   - 回答所有问题
   - 等待结果生成

5. **检查结果**

   **前端：**
   - 浏览器 Console 应显示：`✅ 数据已提交到后端，报告生成中`

   **数据库：**
   ```sql
   SELECT report_id, wechat, persona, pdf_generated, pdf_url
   FROM assessments
   ORDER BY created_at DESC
   LIMIT 1;
   ```

   **Storage：**
   - 进入 Supabase Dashboard > Storage > assessment-reports
   - 应该看到新的 PDF 文件：`reports/[reportId].pdf`

   **企业微信：**
   - 检查企业微信群
   - 应该收到带 PDF 下载链接的通知
   - 点击链接可以下载 PDF

### 快速测试（仅后端）

```powershell
# 使用测试脚本
.\test-backend.ps1
```

检查响应中是否包含 PDF 相关信息。

## PDF 生成方案

### 方案1：HTML PDF API（推荐，需配置）

**优点：**
- 高质量 PDF 输出
- 完美支持中文字符
- 支持完整 HTML/CSS 样式
- 专业排版和配色

**缺点：**
- 需要付费（$9/月起，1000 次生成）
- 依赖外部服务

**配置步骤：**
1. 注册账号：访问 https://htmlpdfapi.com/
2. 获取 API Key
3. 设置环境变量：
   ```powershell
   supabase secrets set HTML_PDF_API_KEY=your_api_key_here
   ```
4. 重新部署 Edge Function

### 方案2：备用文本 PDF（默认，免费）

**优点：**
- 无需配置，开箱即用
- 完全免费
- 无外部依赖
- 支持中文字符

**缺点：**
- 纯文本格式（.txt 文件，但命名为 .pdf）
- 无样式和排版
- 仅适合临时使用

**使用：**
- 不配置 `HTML_PDF_API_KEY` 即自动使用
- 系统会自动回退到此方案

### 方案对比

| 特性 | HTML PDF API | 备用文本 PDF |
|------|-------------|-------------|
| 中文支持 | ✅ 完美 | ✅ 支持 |
| 样式排版 | ✅ 专业 | ❌ 无 |
| 配置难度 | 🟡 需注册 | ✅ 零配置 |
| 成本 | 💰 $9/月 | ✅ 免费 |
| 文件格式 | 📄 真实 PDF | 📝 文本文件 |

### 推荐使用场景

**测试阶段：** 使用方案2（备用文本 PDF）
- 快速验证功能流程
- 无需额外配置
- 零成本

**生产环境：** 使用方案1（HTML PDF API）
- 提供专业的用户体验
- 完整的品牌展示
- 高质量报告输出

## 文件结构

```
supabase/functions/submit-assessment/
├── index.ts          # 主函数（已更新）
├── persona.ts        # 画像计算
├── feishu.ts         # 飞书同步
├── wecom.ts          # 企业微信通知（已更新）
└── pdf.ts            # PDF 生成（新增）

supabase/migrations/
├── 001_create_assessments_table.sql
└── 002_add_pdf_fields.sql  # 新增

Supabase Storage/
└── assessment-reports/
    └── reports/
        ├── 20260303-ABC123.pdf
        └── ...
```

## 数据流

```
用户提交评估
    ↓
Edge Function 接收
    ↓
保存到数据库（pdf_generated=false）
    ↓
生成 HTML 报告
    ↓
转换为 PDF（HTML PDF API 或备用方案）
    ↓
上传到 Supabase Storage
    ↓
获取签名 URL（有效期 1 年）
    ↓
更新数据库（pdf_generated=true, pdf_url=...）
    ↓
发送企业微信通知（包含 PDF 链接）
    ↓
完成
```

## 企业微信通知示例

### 普通画像

```markdown
📊 **新测评完成通知**

**微信号**: zhangsan123
**画像类型**: 交易小白·潜力股
**核心痛点**: 缺乏系统化学习路径，容易走弯路
**报告ID**: 20260303-ABC123

**五维得分**:
> R(风险耐受): 60 | E(执行力): 80 | L(逻辑深度): 72
> F(专注力): 88 | A(心态韧性): 70

**首攻话术建议**:
> 建议从德湃基础体系开始，建立正确的 R-E-L-F 逻辑

📄 **[点击下载完整 PDF 报告](https://...)**
```

### 高危画像（多巴胺枪手）

```markdown
⚠️ **紧急预警 - 新测评完成**

> ⚠️ 爆仓高危画像，请立即跟进！

**微信号**: lisi456
**画像类型**: 多巴胺枪手
**核心痛点**: 系统预警！您在用赌博代替交易
**报告ID**: 20260303-DEF456

**五维得分**:
> R(风险耐受): 20 | E(执行力): -5 | L(逻辑深度): 30
> F(专注力): 25 | A(心态韧性): 8

**首攻话术建议**:
> 请立即停止实盘，参加风控管理专项营

📄 **[点击下载完整 PDF 报告](https://...)**
```

## 故障排查

### 问题1：PDF 未生成

**检查：**
```sql
SELECT report_id, pdf_generated, pdf_url, created_at
FROM assessments
WHERE pdf_generated = FALSE
ORDER BY created_at DESC;
```

**可能原因：**
1. Storage Bucket 未创建
2. HTML PDF API Key 无效
3. 网络连接问题

**解决：**
1. 检查 Supabase Dashboard > Storage
2. 验证 API Key：`supabase secrets list`
3. 查看 Edge Function 日志

### 问题2：企业微信未收到 PDF 链接

**检查：**
- 企业微信通知是否发送成功
- PDF URL 是否有效

**解决：**
```sql
-- 查看最新记录
SELECT report_id, wecom_notified, pdf_url
FROM assessments
ORDER BY created_at DESC
LIMIT 1;
```

如果 `wecom_notified = true` 但未收到通知，检查企业微信 Webhook URL。

### 问题3：PDF 下载链接失效

**原因：** 签名 URL 过期（默认 1 年）

**解决：**
1. 重新生成签名 URL
2. 或设置更长有效期（修改 `pdf.ts`）

### 问题4：PDF 样式不正确

**原因：** 使用了备用文本 PDF 方案

**解决：**
1. 配置 HTML PDF API Key
2. 或自建 Puppeteer 服务

## 性能优化

### 异步处理

PDF 生成不会阻塞 API 响应：
- 用户提交后立即返回成功
- PDF 在后台异步生成
- 生成完成后发送企业微信通知

### 缓存策略

如果需要重新生成 PDF：
```sql
-- 重置 PDF 状态
UPDATE assessments
SET pdf_generated = FALSE, pdf_url = NULL
WHERE report_id = '20260303-ABC123';
```

然后重新触发生成流程。

### 存储清理

定期清理旧 PDF 文件：
```sql
-- 查找 30 天前的记录
SELECT report_id, pdf_url, created_at
FROM assessments
WHERE created_at < NOW() - INTERVAL '30 days'
AND pdf_generated = TRUE;
```

手动删除 Storage 中的文件，或使用 Supabase Storage 生命周期策略。

## 成本分析

### 免费方案
- Supabase Storage: 1GB（约 1000 个 PDF）
- 备用文本 PDF: 无限制
- **总成本**: $0/月

### 付费方案
- Supabase Storage: 1GB（约 1000 个 PDF）
- HTML PDF API: $9/月（1000 次）
- **总成本**: $9/月

### 高级方案
- Supabase Pro: $25/月（100GB 存储）
- 自建 Puppeteer: $5-10/月（服务器）
- **总成本**: $30-35/月

## 下一步

1. ✅ 完成 Storage 配置
2. ✅ 运行数据库迁移
3. ✅ 部署 Edge Function
4. ✅ 测试完整流程
5. ⏭️ 监控使用情况
6. ⏭️ 优化 PDF 样式
7. ⏭️ 添加更多报告内容

## 相关文档

- `STORAGE_SETUP_GUIDE.md` - Storage 配置详细指南
- `EDGE_FUNCTION_DEPLOY_GUIDE.md` - Edge Function 部署指南
- `WECOM_WEBHOOK_GUIDE.md` - 企业微信配置指南
- `FRONTEND_TEST_GUIDE.md` - 前端测试指南
