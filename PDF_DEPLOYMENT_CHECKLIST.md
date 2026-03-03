# PDF 功能部署检查清单

## 前置条件

- [ ] Supabase 项目已创建
- [ ] Edge Function 已部署（submit-assessment）
- [ ] 数据库表已创建（assessments）
- [ ] 企业微信 Webhook 已配置

## 部署步骤

### 1. 创建 Storage Bucket

- [ ] 登录 Supabase Dashboard
- [ ] 进入 Storage 页面
- [ ] 创建新 Bucket：
  - 名称：`assessment-reports`
  - 类型：Private（私有）
  - 文件大小限制：10 MB（可选）
- [ ] 验证 Bucket 创建成功

**验证命令：**
```sql
-- 在 SQL Editor 中执行
SELECT * FROM storage.buckets WHERE name = 'assessment-reports';
```

### 2. 运行数据库迁移

- [ ] 打开 Supabase Dashboard > SQL Editor
- [ ] 复制 `supabase/migrations/002_add_pdf_fields.sql` 内容
- [ ] 执行 SQL 脚本
- [ ] 验证字段已添加

**验证命令：**
```sql
-- 检查新字段
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'assessments' 
AND column_name IN ('pdf_generated', 'pdf_url');
```

### 3. 配置 PDF 生成 API（可选）

- [ ] 注册 HTML PDF API (https://htmlpdfapi.com/)
- [ ] 获取 API Key
- [ ] 设置环境变量：
  ```powershell
  supabase secrets set HTML_PDF_API_KEY=your_api_key_here
  ```
- [ ] 验证设置成功：
  ```powershell
  supabase secrets list
  ```

**注意：** 如果不配置，系统会使用备用文本 PDF 方案。

### 4. 部署更新的 Edge Function

- [ ] 确保所有文件已更新：
  - `index.ts` ✅
  - `persona.ts` ✅
  - `feishu.ts` ✅
  - `wecom.ts` ✅
  - `pdf.ts` ✅（新增）

- [ ] 部署 Edge Function：
  ```powershell
  supabase functions deploy submit-assessment
  ```

- [ ] 验证部署成功：
  - 检查 Supabase Dashboard > Edge Functions
  - 查看部署时间和状态

### 5. 更新前端代码

- [ ] 确认 `assessment.html` 已更新（包含 name 字段）
- [ ] 确认 `personal-info.html` 已创建
- [ ] 测试本地前端：
  ```powershell
  .\start-frontend-local.ps1
  ```

### 6. 端到端测试

- [ ] 访问 `http://localhost:8000/personal-info.html`
- [ ] 填写个人信息（姓名 + 微信号）
- [ ] 完成评估问卷
- [ ] 等待结果生成
- [ ] 检查浏览器 Console：
  ```
  ✅ 数据已提交到后端，报告生成中
  Report ID: 20260303-XXXXXX
  ```

### 7. 验证数据库记录

- [ ] 打开 Supabase Dashboard > Table Editor
- [ ] 查看 `assessments` 表最新记录
- [ ] 验证字段：
  - `wechat`: ✅ 有值
  - `persona`: ✅ 有值
  - `pdf_generated`: ✅ true
  - `pdf_url`: ✅ 有 URL

**验证命令：**
```sql
SELECT 
  report_id, 
  wechat, 
  persona, 
  pdf_generated, 
  pdf_url,
  created_at
FROM assessments
ORDER BY created_at DESC
LIMIT 1;
```

### 8. 验证 Storage 文件

- [ ] 打开 Supabase Dashboard > Storage
- [ ] 进入 `assessment-reports` bucket
- [ ] 查看 `reports/` 文件夹
- [ ] 验证 PDF 文件存在：`[reportId].pdf`
- [ ] 尝试下载 PDF 文件

### 9. 验证企业微信通知

- [ ] 检查企业微信群
- [ ] 验证收到通知消息
- [ ] 验证消息包含：
  - 微信号 ✅
  - 画像类型 ✅
  - 五维得分 ✅
  - PDF 下载链接 ✅
- [ ] 点击 PDF 链接，验证可以下载

### 10. 测试 PDF 内容

- [ ] 下载 PDF 文件
- [ ] 打开 PDF，验证内容：
  - 德湃品牌设计 ✅
  - 基本信息（姓名、微信号、报告编号）✅
  - 画像类型 ✅
  - 五维得分 ✅
  - 核心痛点 ✅
  - 优化建议 ✅

## 故障排查

### PDF 未生成

**检查：**
```sql
SELECT report_id, pdf_generated, created_at
FROM assessments
WHERE pdf_generated = FALSE
ORDER BY created_at DESC;
```

**可能原因：**
1. Storage Bucket 未创建
2. API Key 无效（如果使用 HTML PDF API）
3. 网络问题

**解决：**
1. 重新创建 Bucket
2. 验证 API Key
3. 查看 Edge Function 日志

### 企业微信未收到通知

**检查：**
```sql
SELECT report_id, wecom_notified, pdf_url
FROM assessments
ORDER BY created_at DESC
LIMIT 1;
```

**可能原因：**
1. Webhook URL 错误
2. 网络问题
3. 企业微信限流

**解决：**
1. 验证 Webhook URL
2. 手动测试 Webhook：`.\test-wecom.ps1`
3. 等待几分钟后重试

### PDF 链接无法访问

**可能原因：**
1. 签名 URL 过期
2. Storage 权限问题

**解决：**
```sql
-- 重新生成签名 URL（需要在 Edge Function 中实现）
-- 或检查 Storage 策略
```

## 性能检查

### Edge Function 响应时间

- [ ] 提交评估后，响应时间 < 3 秒
- [ ] PDF 生成时间 < 10 秒（异步）

**检查方法：**
- 查看浏览器 Network 标签
- 查看 Edge Function 日志

### Storage 使用量

- [ ] 检查 Storage 使用量
- [ ] 确保在免费额度内（1GB）

**检查方法：**
- Supabase Dashboard > Settings > Usage

## 安全检查

- [ ] Storage Bucket 设置为 Private
- [ ] 使用签名 URL（不是公开 URL）
- [ ] Service Role Key 未泄露
- [ ] API Key 已加密存储（Secrets）

## 成本检查

- [ ] Supabase Storage: 免费额度内
- [ ] PDF API: 免费额度内或已付费
- [ ] 预估月度成本：$_____

## 文档检查

- [ ] `STORAGE_SETUP_GUIDE.md` 已阅读
- [ ] `PDF_FEATURE_GUIDE.md` 已阅读
- [ ] `PDF_DEPLOYMENT_CHECKLIST.md` 已完成

## 部署完成

- [ ] 所有检查项已完成 ✅
- [ ] 功能正常运行 ✅
- [ ] 团队已通知 ✅

## 下一步

1. 监控使用情况
2. 收集用户反馈
3. 优化 PDF 样式
4. 添加更多报告内容
5. 考虑自动清理旧文件

## 回滚计划

如果出现严重问题，可以回滚：

```powershell
# 1. 回滚 Edge Function
supabase functions deploy submit-assessment --no-verify-jwt

# 2. 回滚数据库（删除新字段）
# 在 SQL Editor 中执行：
ALTER TABLE assessments DROP COLUMN IF EXISTS pdf_generated;
ALTER TABLE assessments DROP COLUMN IF EXISTS pdf_url;

# 3. 删除 Storage Bucket
# 在 Supabase Dashboard > Storage 中手动删除
```

## 联系支持

如果遇到问题：
1. 查看 Edge Function 日志
2. 查看浏览器 Console
3. 查看 `PDF_FEATURE_GUIDE.md` 故障排查部分
4. 联系 Supabase 支持（如果是平台问题）

---

**部署日期：** ___________  
**部署人员：** ___________  
**验证人员：** ___________  
**状态：** ⬜ 进行中 / ⬜ 已完成 / ⬜ 失败
