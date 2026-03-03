# PDF URL 缺失问题修复指南

## 问题描述

- ✅ PDF 文件已生成到 Storage
- ❌ 数据库中 `pdf_url` 字段为空
- ❌ 企业微信通知中没有 PDF 下载链接

## 原因分析

签名 URL 生成失败，可能的原因：
1. Storage API 调用错误
2. 权限配置问题
3. 代码中缺少错误处理

## 解决方案

### 方案 1: 修复现有记录（推荐）

```powershell
# 1. 为现有文件生成签名 URL
.\fix-missing-urls.ps1

# 2. 重新部署 Edge Function（包含改进的错误处理）
supabase functions deploy submit-assessment

# 3. 测试新提交
.\test-pdf-generation.ps1
```

### 方案 2: 使用公开 URL（如果方案 1 失败）

```powershell
# 1. 生成公开 URL
.\generate-public-urls.ps1

# 2. 将 Bucket 改为 Public
```

**将 Bucket 改为 Public 的步骤：**
1. 访问 https://app.supabase.com
2. 选择您的项目
3. 进入 **Storage** > **assessment-reports**
4. 点击右上角的设置图标（齿轮）
5. 勾选 **Public bucket**
6. 点击 **Save**

### 方案 3: 手动修复单个记录

如果只有少数记录需要修复：

1. 在 Supabase Dashboard > Storage > assessment-reports > reports 中找到文件
2. 点击文件，复制 URL
3. 在 Table Editor > assessments 中找到对应记录
4. 更新 `pdf_url` 字段

## 验证修复

### 检查数据库

```powershell
.\check-pdf-status.ps1
```

应该看到：
```
PDF 已生成: True
PDF URL: https://demncbnvfuwibhhnzehz.supabase.co/storage/v1/...
```

### 检查企业微信

重新提交一次评估，企业微信应该收到包含 PDF 链接的消息：

```markdown
📊 **新测评完成通知**

...

📄 **[点击下载完整 PDF 报告](https://...)**
```

## 代码改进

已在 `pdf.ts` 中添加：

1. **错误处理**
   ```typescript
   const { data: urlData, error: urlError } = await supabase.storage
     .from("assessment-reports")
     .createSignedUrl(fileName, 31536000);

   if (urlError) {
     console.error("签名 URL 生成失败:", urlError);
     // 备用方案...
   }
   ```

2. **备用方案**
   ```typescript
   // 如果签名 URL 失败，尝试公开 URL
   const { data: publicUrlData } = supabase.storage
     .from("assessment-reports")
     .getPublicUrl(fileName);
   ```

3. **详细日志**
   ```typescript
   console.log("✓ 签名 URL 已生成");
   console.log(`   URL 长度: ${urlData.signedUrl.length} 字符`);
   ```

## 预防措施

### 1. 监控 Edge Function 日志

在每次提交后检查日志：
- Supabase Dashboard > Edge Functions > submit-assessment > Logs

查找这些关键信息：
- `✓ 签名 URL 已生成` - 成功
- `签名 URL 生成失败` - 失败，需要调查

### 2. 定期检查缺失 URL

运行检查脚本：
```powershell
# 查询缺失 URL 的记录数量
$queryUrl = "$supabaseUrl/rest/v1/assessments?pdf_generated=eq.true&pdf_url=is.null&select=count"
```

### 3. 设置告警

在 Supabase Dashboard 中设置告警：
- 当 `pdf_generated=true` 但 `pdf_url=null` 时发送通知

## 常见问题

### Q1: 签名 URL 和公开 URL 有什么区别？

**签名 URL:**
- 包含访问令牌
- 有过期时间（我们设置为 1 年）
- 更安全，即使 Bucket 是 Private 也能访问

**公开 URL:**
- 不包含令牌
- 永久有效
- 需要 Bucket 设置为 Public

### Q2: 应该使用哪种 URL？

**推荐使用签名 URL**，因为：
- 更安全
- 可以控制访问权限
- 可以设置过期时间

但如果签名 URL 生成失败，可以临时使用公开 URL。

### Q3: 如何测试 URL 是否有效？

```powershell
# 在浏览器中打开 URL，或使用 curl
curl -I "https://your-url-here"
```

应该返回 `200 OK` 或 `302 Found`。

### Q4: URL 过期了怎么办？

签名 URL 有效期为 1 年。如果过期：

1. 运行修复脚本重新生成：
   ```powershell
   .\fix-missing-urls.ps1
   ```

2. 或者改用公开 URL（永久有效）

## 完整修复流程

```powershell
# 1. 诊断问题
.\diagnose-pdf-issue.ps1

# 2. 修复现有记录
.\fix-missing-urls.ps1

# 3. 重新部署（包含改进的代码）
supabase functions deploy submit-assessment

# 4. 测试新提交
.\test-pdf-generation.ps1

# 5. 验证结果
.\check-pdf-status.ps1
```

## 成功标志

当一切正常时：

**测试输出：**
```
✓ 请求成功
  Success: True
  Report ID: RPT-...

数据库记录:
  PDF 已生成: True
  PDF URL: https://demncbnvfuwibhhnzehz.supabase.co/storage/v1/...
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

**点击链接后：**
- 浏览器自动下载 `.txt` 文件
- 文件内容完整可读
- 包含所有评估信息

## 需要帮助？

如果问题仍然存在：

1. 查看 Edge Function 日志
2. 运行 `.\diagnose-pdf-issue.ps1`
3. 检查 Storage Bucket 权限
4. 尝试方案 2（公开 URL）
