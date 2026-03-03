# Supabase Storage 配置指南

## 概述

本指南帮助您配置 Supabase Storage 以存储 PDF 报告文件。

## 步骤

### 1. 创建 Storage Bucket

1. 登录 [Supabase Dashboard](https://app.supabase.com)
2. 选择您的项目
3. 点击左侧菜单 **Storage**
4. 点击 **New bucket** 按钮
5. 填写以下信息：
   - **Name**: `assessment-reports`
   - **Public bucket**: ❌ 不勾选（保持私有）
   - **File size limit**: `10 MB`（可选）
   - **Allowed MIME types**: `application/pdf`（可选）
6. 点击 **Create bucket**

### 2. 配置 Bucket 策略（可选）

如果需要公开访问 PDF 文件，可以设置策略：

```sql
-- 允许所有人读取 PDF 文件（公开访问）
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
USING ( bucket_id = 'assessment-reports' );

-- 允许服务角色上传文件
CREATE POLICY "Service Role Upload"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'assessment-reports' 
  AND auth.role() = 'service_role'
);
```

**注意：** 我们使用签名 URL（Signed URL）来控制访问，因此不需要设置公开策略。

### 3. 验证 Bucket 创建

在 Supabase Dashboard 中：
1. 进入 **Storage** > **assessment-reports**
2. 应该看到空的文件列表
3. 可以手动上传测试文件验证

### 4. 更新数据库表结构

运行迁移脚本添加 PDF 字段：

```powershell
# 在 Supabase Dashboard > SQL Editor 中执行
# 或使用 CLI
supabase db push
```

迁移文件：`supabase/migrations/002_add_pdf_fields.sql`

### 5. 配置环境变量（可选）

如果使用外部 PDF 生成 API（如 HTML PDF API）：

```bash
# 设置 API Key
supabase secrets set HTML_PDF_API_KEY=your_api_key_here
```

**推荐的 PDF 生成服务：**

1. **HTML PDF API** (https://htmlpdfapi.com/)
   - 免费额度：100 次/月
   - 价格：$9/月起
   - 注册后获取 API Key

2. **PDFShift** (https://pdfshift.io/)
   - 免费额度：50 次/月
   - 价格：$19/月起

3. **自建方案**
   - 使用 Puppeteer + Docker
   - 部署到 Fly.io 或 Railway

### 6. 测试 PDF 生成

完成配置后，提交一次测评：

1. 访问前端页面
2. 完成评估
3. 检查 Supabase Storage 是否有新文件
4. 检查企业微信是否收到带 PDF 链接的通知

## 文件结构

Storage 中的文件路径：
```
assessment-reports/
  └── reports/
      ├── 20260303-ABC123.pdf
      ├── 20260303-DEF456.pdf
      └── ...
```

## 签名 URL

系统使用签名 URL 来控制访问：
- **有效期**: 1 年（31536000 秒）
- **格式**: `https://[project].supabase.co/storage/v1/object/sign/assessment-reports/reports/[reportId].pdf?token=...`

## 数据库字段

新增字段：
- `pdf_generated` (BOOLEAN): PDF 是否已生成
- `pdf_url` (TEXT): PDF 下载 URL

查询示例：
```sql
-- 查看所有已生成 PDF 的记录
SELECT report_id, wechat, persona, pdf_url, created_at
FROM assessments
WHERE pdf_generated = TRUE
ORDER BY created_at DESC;

-- 查看 PDF 生成失败的记录
SELECT report_id, wechat, persona, created_at
FROM assessments
WHERE pdf_generated = FALSE
ORDER BY created_at DESC;
```

## 企业微信通知格式

生成 PDF 后，企业微信通知会包含下载链接：

```markdown
📊 **新测评完成通知**

**微信号**: zhangsan123
**画像类型**: 交易小白·潜力股
**核心痛点**: 缺乏系统化学习路径
**报告ID**: 20260303-ABC123

**五维得分**:
> R(风险耐受): 60 | E(执行力): 80 | L(逻辑深度): 72
> F(专注力): 88 | A(心态韧性): 70

**首攻话术建议**:
> 建议从德湃基础体系开始，建立正确的 R-E-L-F 逻辑

📄 **[点击下载完整 PDF 报告](https://...)**
```

## 故障排查

### 问题1：Bucket 不存在

**错误信息：** `Bucket not found`

**解决方案：**
1. 检查 Bucket 名称是否为 `assessment-reports`
2. 在 Supabase Dashboard 中手动创建 Bucket

### 问题2：上传权限不足

**错误信息：** `Permission denied`

**解决方案：**
1. 确保使用 Service Role Key（不是 Anon Key）
2. 检查环境变量 `SUPABASE_SERVICE_ROLE_KEY` 是否正确

### 问题3：PDF 生成失败

**错误信息：** `PDF generation failed`

**解决方案：**
1. 检查是否配置了 `HTML_PDF_API_KEY`
2. 如果没有配置，系统会使用备用方案（简单文本 PDF）
3. 查看 Edge Function 日志获取详细错误信息

### 问题4：签名 URL 过期

**错误信息：** `URL expired`

**解决方案：**
- 签名 URL 有效期为 1 年
- 如果需要更长有效期，修改 `pdf.ts` 中的 `createSignedUrl` 参数
- 或者使用公开 Bucket + 公开 URL

## 安全建议

1. **不要公开 Bucket**
   - 使用签名 URL 控制访问
   - 避免未授权下载

2. **定期清理旧文件**
   - 设置自动清理策略
   - 或手动删除过期报告

3. **监控存储使用量**
   - Supabase 免费版有 1GB 存储限制
   - 超出后需要升级套餐

4. **备份重要报告**
   - 定期导出到其他存储服务
   - 避免数据丢失

## 成本估算

### Supabase Storage
- **免费版**: 1GB 存储 + 2GB 传输/月
- **Pro 版**: $25/月，包含 100GB 存储 + 200GB 传输
- **超出费用**: $0.021/GB 存储，$0.09/GB 传输

### PDF 生成 API
- **HTML PDF API**: $9/月（1000 次）
- **PDFShift**: $19/月（1000 次）
- **自建**: 服务器成本（约 $5-10/月）

### 预估
假设每月 100 次评估：
- Supabase Storage: 免费（约 10MB）
- PDF API: $9/月
- **总计**: ~$9/月

## 下一步

1. ✅ 创建 Storage Bucket
2. ✅ 运行数据库迁移
3. ✅ 配置 PDF API（可选）
4. ✅ 部署更新的 Edge Function
5. ✅ 测试完整流程

## 相关文档

- [Supabase Storage 文档](https://supabase.com/docs/guides/storage)
- [签名 URL 文档](https://supabase.com/docs/guides/storage/serving/downloads#creating-signed-urls)
- [HTML PDF API 文档](https://htmlpdfapi.com/docs)
