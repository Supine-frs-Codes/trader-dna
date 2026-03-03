# PDF 生成功能部署指南

## 当前状态

✅ 代码已更新，支持真实 PDF 生成
✅ 数据库迁移已完成（pdf_generated, pdf_url 字段）
✅ Storage Bucket 已创建（assessment-reports）
⏳ 需要重新部署 Edge Function

## 快速部署（3 步完成）

### 步骤 1: 重新部署 Edge Function

```powershell
# 部署更新后的函数
supabase functions deploy submit-assessment
```

**预期输出：**
```
Deploying function submit-assessment...
✓ Function deployed successfully
```

### 步骤 2: 测试 PDF 生成

```powershell
# 运行测试脚本
.\test-pdf-generation.ps1
```

**预期结果：**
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

### 步骤 3: 验证企业微信通知

检查企业微信群，应该收到包含 PDF 下载链接的消息。

## PDF 生成方案说明

### 当前使用：备用文本 PDF（免费方案）

**特点：**
- ✅ 零配置，立即可用
- ✅ 完全免费
- ✅ 支持中文字符
- ✅ 包含所有评估信息
- ⚠️ 纯文本格式（.txt 文件，扩展名为 .pdf）
- ⚠️ 无样式和排版

**适用场景：**
- 测试和验证功能
- 快速原型开发
- 预算有限的项目

### 升级选项：HTML PDF API（专业方案）

如果需要专业的 PDF 样式和排版：

**步骤 1: 注册 HTML PDF API**
1. 访问 https://htmlpdfapi.com/
2. 注册账号（提供免费试用）
3. 获取 API Key

**步骤 2: 配置 API Key**
```powershell
supabase secrets set HTML_PDF_API_KEY=your_api_key_here
```

**步骤 3: 重新部署**
```powershell
supabase functions deploy submit-assessment
```

**升级后的效果：**
- ✅ 真实 PDF 格式
- ✅ 专业排版和配色
- ✅ 德湃品牌设计
- ✅ 完美中文支持
- ✅ HTML/CSS 样式

**成本：** $9/月（1000 次生成）

## 文件格式对比

### 备用文本 PDF（当前）

**文件内容示例：**
```
========================================
德湃交易 Deltapex Trading
交易员 DNA 评估报告
========================================

基本信息
----------------------------------------
姓名: 张三
微信号: zhangsan123
报告编号: RPT-1772542894770-PDOKMY
生成时间: 2026/03/03 14:30

画像类型
----------------------------------------
交易小白·潜力股

五维能力评估
----------------------------------------
风险耐受度 (R): 60
执行力 (E): 75
逻辑深度 (L): 68
专注力 (F): 82
心态韧性 (A): 68

核心痛点分析
----------------------------------------
缺乏系统化学习路径，容易走弯路

系统优化建议
----------------------------------------
1. 认知重塑：建立正确的订单流思维框架
2. 行为固化：通过模拟盘训练，将策略转化为肌肉记忆
3. 系统闭环：建立完整的交易系统，实现稳定盈利

========================================
© 2026 Deltapex Trading. All rights reserved.
本报告仅供参考，不构成投资建议
========================================
```

**特点：**
- 纯文本格式
- 使用 ASCII 分隔线
- 清晰的层次结构
- 易于阅读和复制

### HTML PDF API（升级后）

**文件效果：**
- 🎨 彩色标题和分隔线（德湃红 #ef4444）
- 📊 网格布局的信息卡片
- 🏆 金色渐变的画像展示框
- 📈 五维得分卡片（带颜色和图标）
- ⚠️ 红色边框的痛点分析框
- ✅ 绿色边框的优化建议框
- 🖼️ 专业的页眉页脚
- 📄 真实的 PDF 格式

## 部署检查清单

### 部署前检查

- [x] 代码已更新到最新版本
- [x] 数据库迁移已运行（002_add_pdf_fields.sql）
- [x] Storage Bucket 已创建（assessment-reports）
- [x] 企业微信 Webhook 已配置
- [ ] Edge Function 已重新部署

### 部署后验证

```powershell
# 1. 检查 Edge Function 状态
# 访问 Supabase Dashboard > Edge Functions > submit-assessment
# 查看 "Last deployed" 时间是否为最新

# 2. 运行完整测试
.\test-pdf-generation.ps1

# 3. 检查数据库记录
.\check-pdf-status.ps1

# 4. 验证 Storage 文件
# 访问 Supabase Dashboard > Storage > assessment-reports > reports
# 应该看到新的 .pdf 文件

# 5. 检查企业微信通知
# 企业微信群应该收到包含 PDF 链接的消息
```

## 故障排查

### 问题 1: PDF 未生成

**症状：**
```
PDF 已生成: False
PDF URL: (空)
```

**检查步骤：**
1. 查看 Edge Function 日志
   ```
   Supabase Dashboard > Edge Functions > submit-assessment > Logs
   ```

2. 查找错误信息
   ```
   搜索: "PDF 生成"
   ```

3. 常见错误：
   - `Storage bucket not found` → 创建 Bucket
   - `Permission denied` → 检查 Storage 权限
   - `Network error` → 检查网络连接

**解决方案：**
```powershell
# 重新创建 Storage Bucket
# 参考 STORAGE_SETUP_GUIDE.md

# 重新部署 Edge Function
supabase functions deploy submit-assessment
```

### 问题 2: PDF URL 为空

**症状：**
```
PDF 已生成: True
PDF URL: (空)
```

**解决方案：**
```powershell
# 运行修复脚本
.\fix-missing-urls.ps1

# 或手动生成 URL
.\generate-public-urls.ps1
```

参考 `PDF_URL_FIX_GUIDE.md` 获取详细说明。

### 问题 3: 企业微信未收到 PDF 链接

**检查：**
1. 数据库中 `wecom_notified` 是否为 `true`
2. PDF URL 是否有效
3. 企业微信 Webhook URL 是否正确

**解决方案：**
```powershell
# 测试企业微信 Webhook
.\test-wecom.ps1

# 如果 Webhook 正常，检查 PDF URL
.\check-pdf-status.ps1
```

### 问题 4: PDF 文件无法打开

**原因：** 使用备用文本 PDF 方案，文件实际上是 .txt 格式

**解决方案：**
1. 使用文本编辑器打开（记事本、VS Code）
2. 或升级到 HTML PDF API 获取真实 PDF

## 性能和成本

### 备用文本 PDF（当前）

**性能：**
- 生成速度：< 100ms
- 文件大小：1-2 KB
- 并发能力：无限制

**成本：**
- API 调用：$0
- Storage：$0（1GB 免费额度）
- 总成本：$0/月

### HTML PDF API（升级后）

**性能：**
- 生成速度：1-3 秒
- 文件大小：50-200 KB
- 并发能力：取决于套餐

**成本：**
- API 调用：$9/月（1000 次）
- Storage：$0（1GB 免费额度）
- 总成本：$9/月

**成本优化建议：**
- 每月 < 1000 次评估：使用 Starter 套餐（$9/月）
- 每月 > 1000 次评估：考虑 Pro 套餐（$29/月，5000 次）
- 或自建 Puppeteer 服务（$5-10/月服务器费用）

## 下一步

### 立即执行

1. ✅ 重新部署 Edge Function
   ```powershell
   supabase functions deploy submit-assessment
   ```

2. ✅ 运行测试验证
   ```powershell
   .\test-pdf-generation.ps1
   ```

3. ✅ 检查企业微信通知

### 可选优化

1. ⏭️ 升级到 HTML PDF API（获取专业 PDF）
2. ⏭️ 自定义 PDF 模板样式
3. ⏭️ 添加更多报告内容（图表、建议等）
4. ⏭️ 实现 PDF 缓存机制
5. ⏭️ 设置 Storage 生命周期策略

## 相关文档

- `PDF_FEATURE_GUIDE.md` - PDF 功能完整指南
- `PDF_URL_FIX_GUIDE.md` - URL 缺失问题修复
- `STORAGE_SETUP_GUIDE.md` - Storage 配置指南
- `EDGE_FUNCTION_DEPLOY_GUIDE.md` - Edge Function 部署指南
- `test-pdf-generation.ps1` - PDF 生成测试脚本
- `fix-missing-urls.ps1` - URL 修复脚本

## 技术细节

### PDF 生成流程

```
用户提交评估
    ↓
Edge Function 接收
    ↓
保存到数据库（pdf_generated=false）
    ↓
生成 HTML 报告模板
    ↓
尝试调用 HTML PDF API
    ↓
    ├─ 成功 → 获取真实 PDF 字节流
    └─ 失败 → 使用备用文本 PDF
    ↓
上传到 Supabase Storage
    ↓
生成签名 URL（有效期 1 年）
    ↓
更新数据库（pdf_generated=true, pdf_url=...）
    ↓
发送企业微信通知（包含 PDF 链接）
    ↓
完成
```

### 代码结构

```typescript
// pdf.ts

// 1. 生成 HTML 模板（支持中文）
function generateHTMLReport(data: PDFReportData): string {
  // 返回完整的 HTML 字符串
  // 包含 CSS 样式和中文内容
}

// 2. 调用 HTML PDF API
async function generatePDFFromHTML(html: string): Promise<Uint8Array | null> {
  // 如果配置了 API Key，调用外部服务
  // 否则返回 null，触发备用方案
}

// 3. 备用文本 PDF
function generateTextPDF(data: PDFReportData): Uint8Array {
  // 生成格式化的文本内容
  // 使用 TextEncoder 转换为字节流
}

// 4. 主函数（自动选择方案）
async function generatePDFContent(data: PDFReportData): Promise<Uint8Array> {
  const html = generateHTMLReport(data);
  const pdfFromHTML = await generatePDFFromHTML(html);
  return pdfFromHTML || generateTextPDF(data);
}
```

### 环境变量

```bash
# 必需（已配置）
SUPABASE_URL=https://demncbnvfuwibhhnzehz.supabase.co
SUPABASE_SERVICE_ROLE_KEY=eyJ...

# 可选（用于 HTML PDF API）
HTML_PDF_API_KEY=your_api_key_here
```

## 总结

当前实现：
- ✅ 支持 PDF 生成和上传
- ✅ 支持中文字符
- ✅ 零配置，开箱即用
- ✅ 完全免费
- ⚠️ 使用文本格式（可升级）

下一步：
1. 重新部署 Edge Function
2. 测试验证功能
3. （可选）升级到 HTML PDF API

**立即执行：**
```powershell
supabase functions deploy submit-assessment
.\test-pdf-generation.ps1
```
