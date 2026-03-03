# PDF 功能最终部署说明

## 当前状态

✅ 代码已更新完成
✅ 支持多个 PDF API 服务
✅ 默认使用免费文本 PDF
✅ 可选升级到真实 PDF

## 立即部署（使用免费方案）

### 方案 A: 免费文本 PDF（推荐先使用）

**特点：**
- ✅ 零配置
- ✅ 完全免费
- ✅ 支持中文
- ✅ 立即可用
- ⚠️ 纯文本格式

**部署步骤：**

```powershell
# 1. 部署 Edge Function
supabase functions deploy submit-assessment

# 2. 测试
.\test-pdf-generation.ps1
```

就这么简单！

### 方案 B: 真实 PDF（可选升级）

**特点：**
- ✅ 真实 PDF 格式
- ✅ 专业排版
- ✅ 彩色样式
- 💰 需要付费 API

**推荐服务：**

1. **PDFShift**（最推荐）
   - 官网: https://pdfshift.io/
   - 免费: 50 次/月
   - 付费: $17/月（5,000 次）

2. **HTML2PDF Rocket**
   - 官网: https://html2pdfrocket.com/
   - 免费: 200 次/月
   - 付费: $9/月（2,000 次）

3. **API2PDF**
   - 官网: https://www.api2pdf.com/
   - 试用: 100 次
   - 付费: $9/月（1,000 次）

**配置步骤：**

```powershell
# 1. 运行配置向导
.\configure-pdf-api.ps1

# 2. 按照提示完成配置

# 3. 部署
supabase functions deploy submit-assessment

# 4. 测试
.\test-pdf-generation.ps1
```

或者手动配置：

```powershell
# 1. 注册 PDFShift: https://pdfshift.io/
# 2. 获取 API Key
# 3. 配置 Secret
supabase secrets set PDF_API_KEY=your_api_key_here

# 4. 部署
supabase functions deploy submit-assessment
```

## 部署检查清单

### 部署前

- [x] 代码已更新到最新版本
- [x] 数据库迁移已完成（002_add_pdf_fields.sql）
- [x] Storage Bucket 已创建（assessment-reports）
- [x] 企业微信 Webhook 已配置
- [ ] 选择 PDF 方案（免费文本 or 真实 PDF）
- [ ] 如果选择真实 PDF，已配置 PDF_API_KEY
- [ ] Edge Function 准备部署

### 部署

```powershell
# 执行部署命令
supabase functions deploy submit-assessment
```

**预期输出：**
```
Deploying function submit-assessment...
Bundling submit-assessment
Deploying submit-assessment (project ref: demncbnvfuwibhhnzehz)
✓ Function deployed successfully
```

### 部署后验证

```powershell
# 1. 运行测试
.\test-pdf-generation.ps1
```

**预期结果（免费文本 PDF）：**
```
✓ 请求成功
  Success: True
  Report ID: RPT-...

数据库记录:
  PDF 已生成: True
  PDF URL: https://...
  企业微信已通知: True

✅ PDF 生成成功!
```

**预期结果（真实 PDF）：**
```
✓ 请求成功
  Success: True
  Report ID: RPT-...

Edge Function 日志:
  使用 PDF API 生成真实 PDF...
  ✓ PDFShift API 生成成功
  ✓ PDF 已生成，大小: 156789 bytes

✅ PDF 生成成功!
```

```powershell
# 2. 检查企业微信通知
# 应该收到包含 PDF 下载链接的消息

# 3. 下载并打开 PDF
# 免费方案: 用文本编辑器打开
# 真实 PDF: 用 PDF 阅读器打开
```

## 验证 PDF 格式

### 免费文本 PDF

**文件特征：**
- 扩展名: `.pdf`
- 实际格式: 纯文本
- 打开方式: 文本编辑器（记事本、VS Code）
- 内容: 格式化的文本，使用 ASCII 分隔线

**示例内容：**
```
========================================
德湃交易 Deltapex Trading
交易员 DNA 评估报告
========================================

基本信息
----------------------------------------
姓名: 张三
微信号: zhangsan123
...
```

### 真实 PDF

**文件特征：**
- 扩展名: `.pdf`
- 实际格式: PDF
- 打开方式: PDF 阅读器（Adobe Reader、浏览器）
- 内容: 彩色样式、专业排版

**视觉特征：**
- ✅ 红色标题（德湃红 #ef4444）
- ✅ 网格布局
- ✅ 金色渐变的画像框
- ✅ 彩色得分卡片
- ✅ 专业页眉页脚

## 常见问题

### Q1: 我应该选择哪个方案？

**答：建议先使用免费文本 PDF**

理由：
- 零配置，立即可用
- 完全免费
- 包含所有信息
- 可以随时升级

如果用户反馈需要更专业的格式，再升级到真实 PDF。

### Q2: 如何从免费方案升级到真实 PDF？

**答：三步完成**

```powershell
# 1. 注册 PDF API 服务（推荐 PDFShift）
# 访问 https://pdfshift.io/

# 2. 配置 API Key
supabase secrets set PDF_API_KEY=your_api_key_here

# 3. 重新部署
supabase functions deploy submit-assessment
```

不需要修改代码，系统会自动切换！

### Q3: 升级后还能回退吗？

**答：可以**

```powershell
# 删除 API Key
supabase secrets unset PDF_API_KEY

# 重新部署
supabase functions deploy submit-assessment
```

系统会自动回退到免费文本 PDF。

### Q4: 如何查看 Edge Function 日志？

**答：**

1. 访问 https://app.supabase.com
2. 选择您的项目
3. 进入 **Edge Functions** > **submit-assessment** > **Logs**
4. 查找关键信息：
   - `使用 PDF API 生成真实 PDF...` - 正在使用 API
   - `✓ PDFShift API 生成成功` - API 调用成功
   - `使用备用文本 PDF 方案...` - 使用免费方案

### Q5: PDF 生成失败怎么办？

**答：系统会自动回退**

即使配置了 PDF API，如果调用失败，系统也会自动使用免费文本 PDF，不会影响用户使用。

日志会显示：
```
PDFShift API 失败: 401 Unauthorized
使用备用文本 PDF 方案...
✓ PDF 已生成，大小: 1234 bytes
```

### Q6: 如何监控 PDF API 使用量？

**答：在 PDF 服务商的 Dashboard 中**

例如 PDFShift：
1. 登录 https://pdfshift.io/
2. 查看 Dashboard
3. 可以看到：
   - 本月已使用次数
   - 剩余次数
   - 使用趋势

建议设置告警，避免超出限额。

## 成本分析

### 免费方案

**成本：** $0/月

**包含：**
- 无限次 PDF 生成
- Supabase Storage（1GB 免费）
- 所有功能

**适用：**
- 测试和开发
- 预算有限
- 小规模使用

### 真实 PDF 方案

**成本：** $17-49/月（根据使用量）

**示例：**

| 每月评估量 | 推荐服务 | 成本 |
|-----------|---------|------|
| < 50 | PDFShift Free | $0 |
| 50-200 | HTML2PDF Rocket Free | $0 |
| 200-1000 | API2PDF Basic | $9/月 |
| 1000-5000 | PDFShift Starter | $17/月 |
| > 5000 | PDFShift Pro | $49/月 |

## 下一步

### 立即执行

```powershell
# 1. 部署 Edge Function（使用免费方案）
supabase functions deploy submit-assessment

# 2. 测试
.\test-pdf-generation.ps1

# 3. 检查企业微信通知
```

### 可选升级

如果需要真实 PDF：

```powershell
# 1. 运行配置向导
.\configure-pdf-api.ps1

# 2. 重新部署
supabase functions deploy submit-assessment

# 3. 测试
.\test-pdf-generation.ps1
```

## 相关文档

- `PDF_API_配置指南.md` - 详细的 API 配置说明
- `PDF_切换完成说明.md` - 功能说明
- `PDF_GENERATION_DEPLOY.md` - 完整部署指南
- `PDF_FEATURE_GUIDE.md` - 功能详细指南
- `configure-pdf-api.ps1` - 配置向导脚本
- `test-pdf-generation.ps1` - 测试脚本

## 技术支持

如果遇到问题：

1. 查看 Edge Function 日志
2. 运行 `.\diagnose-pdf-issue.ps1`
3. 查看相关文档
4. 检查 PDF API 服务状态

## 总结

**当前实现：**
- ✅ 支持免费文本 PDF（默认）
- ✅ 支持真实 PDF（可选）
- ✅ 自动回退机制
- ✅ 零配置即可使用

**推荐路径：**
1. 先部署免费方案，验证功能
2. 如果需要，再升级到真实 PDF
3. 根据使用量选择合适的服务商

**现在就开始：**
```powershell
supabase functions deploy submit-assessment
```
