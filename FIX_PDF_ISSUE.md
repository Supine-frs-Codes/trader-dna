# 修复 PDF 生成问题

## 当前状态

根据测试结果：
- ✅ 企业微信通知已发送
- ❌ PDF 生成失败
- ❌ 飞书同步失败

## 诊断步骤

### 1. 运行综合诊断

```powershell
.\diagnose-pdf-issue.ps1
```

这会检查：
- 环境配置
- 数据库表结构
- Storage Bucket
- Edge Function 文件
- API 连接

### 2. 检查 Storage 配置

```powershell
.\check-storage.ps1
```

### 3. 创建 Storage Bucket（如果不存在）

```powershell
.\create-storage-bucket.ps1
```

或者手动创建：
1. 访问 https://app.supabase.com
2. 选择您的项目
3. 点击左侧 **Storage**
4. 点击 **New bucket**
5. 填写：
   - Name: `assessment-reports`
   - Public: 不勾选（Private）
6. 点击 **Create bucket**

## 修复步骤

### 步骤 1: 确保 Storage Bucket 存在

```powershell
# 自动创建
.\create-storage-bucket.ps1

# 或检查是否已存在
.\check-storage.ps1
```

### 步骤 2: 确保数据库迁移已执行

在 Supabase Dashboard > SQL Editor 中执行：

```sql
-- 添加 PDF 相关字段
ALTER TABLE assessments
ADD COLUMN IF NOT EXISTS pdf_generated BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS pdf_url TEXT;

-- 添加索引
CREATE INDEX IF NOT EXISTS idx_assessments_pdf_generated ON assessments(pdf_generated);

-- 验证
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'assessments' 
AND column_name IN ('pdf_generated', 'pdf_url');
```

### 步骤 3: 重新部署 Edge Function

```powershell
supabase functions deploy submit-assessment
```

确保看到成功消息：
```
Deploying Function submit-assessment (project ref: ...)
✓ Deployed Function submit-assessment
```

### 步骤 4: 测试 PDF 生成

```powershell
.\test-pdf-generation.ps1
```

期望结果：
- ✅ PDF 已生成: True
- ✅ PDF URL: https://...
- ✅ 企业微信已通知: True

## 查看详细日志

### 在 Supabase Dashboard 中查看日志

1. 访问 https://app.supabase.com
2. 选择您的项目
3. 点击左侧 **Edge Functions**
4. 点击 **submit-assessment**
5. 点击 **Logs** 标签
6. 查看最新的日志输出

### 查找关键日志

查找这些日志消息：

**成功的日志：**
```
========================================
开始生成报告: RPT-...
用户: 测试用户 (test_...)
画像: 交易小白·潜力股
========================================
✓ 文本报告已生成，长度: 456 字符
✓ PDF 数据已生成，大小: 456 bytes
上传文件: reports/RPT-....txt, 大小: 456 bytes
✓ 文件上传成功
✓ 签名 URL 已生成
✅ 报告生成成功!
========================================
```

**失败的日志：**
```
❌ 报告上传失败
Supabase 配置缺失
或
文件上传失败: Bucket not found
或
上传异常: ...
```

## 常见问题

### 问题 1: Bucket not found

**原因：** Storage Bucket 未创建

**解决：**
```powershell
.\create-storage-bucket.ps1
```

### 问题 2: Permission denied

**原因：** Service Role Key 不正确或权限不足

**解决：**
1. 检查 `.env` 中的 `SUPABASE_SERVICE_ROLE_KEY`
2. 在 Supabase Dashboard > Settings > API 中获取正确的 Key
3. 更新 `.env` 文件
4. 重新部署 Edge Function

### 问题 3: Column does not exist

**原因：** 数据库迁移未执行

**解决：**
在 Supabase Dashboard > SQL Editor 中执行 `002_add_pdf_fields.sql`

### 问题 4: PDF 生成成功但企业微信没有链接

**原因：** 企业微信通知在 PDF 生成之前发送

**解决：**
这个问题已在代码中修复，PDF URL 会传递给企业微信通知。
重新部署 Edge Function 即可。

## 验证修复

运行完整测试：

```powershell
# 1. 诊断
.\diagnose-pdf-issue.ps1

# 2. 创建 Bucket（如果需要）
.\create-storage-bucket.ps1

# 3. 部署
supabase functions deploy submit-assessment

# 4. 测试
.\test-pdf-generation.ps1

# 5. 检查结果
.\check-pdf-status.ps1
```

## 成功标志

当一切正常时，你应该看到：

**测试输出：**
```
✓ 请求成功
  Success: True
  Report ID: RPT-...
  Message: 测评数据已提交成功

数据库记录:
  PDF 已生成: True
  PDF URL: https://...
  企业微信已通知: True

✅ PDF 生成成功!
✅ 企业微信通知已发送
```

**企业微信消息：**
```markdown
📊 **新测评完成通知**

**微信号**: test_...
**画像类型**: 交易小白·潜力股
...

📄 **[点击下载完整 PDF 报告](https://...)**
```

## 需要帮助？

如果问题仍然存在：

1. 运行诊断脚本并截图
2. 查看 Edge Function 日志并复制错误信息
3. 检查 Storage 页面是否有 `assessment-reports` bucket
4. 确认数据库表有 `pdf_generated` 和 `pdf_url` 字段

## 快速修复命令

```powershell
# 一键修复（按顺序执行）
.\create-storage-bucket.ps1
supabase functions deploy submit-assessment
.\test-pdf-generation.ps1
```
