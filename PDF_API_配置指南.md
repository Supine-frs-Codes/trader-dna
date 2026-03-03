# PDF API 配置指南

## 概述

本指南将帮助您配置 HTML to PDF API 服务，将文本格式的 PDF 升级为真实的专业 PDF。

## 为什么需要配置 PDF API？

### 当前方案（免费文本 PDF）
- ✅ 零配置，立即可用
- ✅ 完全免费
- ✅ 支持中文
- ⚠️ 纯文本格式，无样式

### 升级后（HTML PDF API）
- ✅ 真实 PDF 格式
- ✅ 彩色标题和分隔线
- ✅ 专业网格布局
- ✅ 德湃品牌设计
- 💰 根据服务商不同，价格不同

## 推荐的 PDF API 服务

### 方案 1: PDFShift（推荐）

**官网：** https://pdfshift.io/

**优点：**
- ✅ 每月 50 次免费额度（永久）
- ✅ 支持中文字符
- ✅ 基于 Chromium，完美支持现代 CSS
- ✅ 简单易用的 API
- ✅ 99.99% 可用性

**价格：**
- Free: 50 次/月（永久免费）
- Starter: $17/月（5,000 次）
- Pro: $49/月（25,000 次）

**适用场景：**
- 测试和小规模使用（免费额度）
- 中小型团队

### 方案 2: API2PDF

**官网：** https://www.api2pdf.com/

**优点：**
- ✅ 提供免费试用
- ✅ 支持多种转换引擎
- ✅ 价格相对便宜
- ✅ 支持中文

**价格：**
- Free Trial: 100 次
- Basic: $9/月（1,000 次）
- Pro: $29/月（5,000 次）

**适用场景：**
- 预算有限的团队
- 需要灵活定价

### 方案 3: PDFLayer

**官网：** https://pdflayer.com/

**优点：**
- ✅ 每月 100 次免费额度
- ✅ 简单的 REST API
- ✅ 支持中文

**价格：**
- Free: 100 次/月
- Basic: $9.99/月（1,000 次）
- Professional: $39.99/月（10,000 次）

**适用场景：**
- 小规模使用
- 简单的 PDF 需求

### 方案 4: HTML2PDF Rocket

**官网：** https://html2pdfrocket.com/

**优点：**
- ✅ 每月 200 次免费额度
- ✅ 支持中文
- ✅ 简单易用

**价格：**
- Free: 200 次/月
- Starter: $9/月（2,000 次）
- Business: $29/月（10,000 次）

**适用场景：**
- 测试和开发
- 小型项目

## 推荐选择

**测试阶段：** PDFShift（50 次/月免费）或 HTML2PDF Rocket（200 次/月免费）

**生产环境：**
- 小规模（< 1000 次/月）：API2PDF Basic（$9/月）
- 中等规模（1000-5000 次/月）：PDFShift Starter（$17/月）
- 大规模（> 5000 次/月）：PDFShift Pro（$49/月）

## 配置步骤（以 PDFShift 为例）

### 步骤 1: 注册 PDFShift

1. **访问官网**
   ```
   https://pdfshift.io/
   ```

2. **点击 "Sign Up" 或 "Get Started"**

3. **填写注册信息**
   - Email（邮箱）
   - Password（密码）

4. **验证邮箱**
   - 检查邮箱收件箱
   - 点击验证链接

5. **登录账号**
   - 使用注册的邮箱和密码登录

### 步骤 2: 获取 API Key

1. **进入 Dashboard**
   - 登录后自动跳转到控制面板

2. **找到 API Key**
   - 在 Dashboard 首页或 "API Keys" / "Settings" 页面
   - 应该看到类似这样的内容：
     ```
     API Key: api_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
     ```

3. **复制 API Key**
   - 点击 "Copy" 按钮
   - 或手动选择并复制整个 Key

**注意：** 不同服务的 API Key 格式可能不同：
- PDFShift: `api_xxxxxxxx`
- API2PDF: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`
- PDFLayer: `xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`

### 步骤 3: 更新代码以支持您选择的服务

由于不同服务的 API 调用方式不同，需要修改 `pdf.ts` 文件。

**选项 A: 使用 PDFShift（推荐）**

打开 `supabase/functions/submit-assessment/pdf.ts`，找到 `generatePDFFromHTML` 函数，替换为：

```typescript
async function generatePDFFromHTML(html: string): Promise<Uint8Array | null> {
  try {
    const apiKey = Deno.env.get("PDF_API_KEY");
    
    if (apiKey) {
      console.log("使用 PDFShift API 生成 PDF...");
      
      // PDFShift API 调用
      const response = await fetch("https://api.pdfshift.io/v3/convert/pdf", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Basic ${btoa(apiKey + ":")}`,
        },
        body: JSON.stringify({
          source: html,
          format: "A4",
          margin: "20mm",
        }),
      });

      if (response.ok) {
        const pdfBuffer = await response.arrayBuffer();
        console.log("✓ PDFShift API 生成成功");
        return new Uint8Array(pdfBuffer);
      } else {
        console.error("PDFShift API 失败:", response.status, await response.text());
      }
    }
  } catch (error) {
    console.error("PDFShift API 调用异常:", error);
  }

  console.log("使用备用文本 PDF 方案...");
  return null;
}
```

**选项 B: 使用 API2PDF**

```typescript
async function generatePDFFromHTML(html: string): Promise<Uint8Array | null> {
  try {
    const apiKey = Deno.env.get("PDF_API_KEY");
    
    if (apiKey) {
      console.log("使用 API2PDF 生成 PDF...");
      
      const response = await fetch("https://v2.api2pdf.com/chrome/html", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": apiKey,
        },
        body: JSON.stringify({
          html: html,
          inlinePdf: true,
          fileName: "report.pdf",
        }),
      });

      if (response.ok) {
        const result = await response.json();
        // API2PDF 返回 base64 编码的 PDF
        const pdfBase64 = result.pdf;
        const pdfBuffer = Uint8Array.from(atob(pdfBase64), c => c.charCodeAt(0));
        console.log("✓ API2PDF 生成成功");
        return pdfBuffer;
      } else {
        console.error("API2PDF 失败:", response.status, await response.text());
      }
    }
  } catch (error) {
    console.error("API2PDF 调用异常:", error);
  }

  console.log("使用备用文本 PDF 方案...");
  return null;
}
```

**选项 C: 使用 PDFLayer**

```typescript
async function generatePDFFromHTML(html: string): Promise<Uint8Array | null> {
  try {
    const apiKey = Deno.env.get("PDF_API_KEY");
    
    if (apiKey) {
      console.log("使用 PDFLayer API 生成 PDF...");
      
      // PDFLayer 需要先上传 HTML，然后转换
      const response = await fetch(`https://api.pdflayer.com/api/convert?access_key=${apiKey}`, {
        method: "POST",
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: `document_html=${encodeURIComponent(html)}&page_size=A4`,
      });

      if (response.ok) {
        const pdfBuffer = await response.arrayBuffer();
        console.log("✓ PDFLayer API 生成成功");
        return new Uint8Array(pdfBuffer);
      } else {
        console.error("PDFLayer API 失败:", response.status, await response.text());
      }
    }
  } catch (error) {
    console.error("PDFLayer API 调用异常:", error);
  }

  console.log("使用备用文本 PDF 方案...");
  return null;
}
```

### 步骤 4: 配置到 Supabase

**方式 1: 使用命令行（推荐）**

```powershell
# 在项目根目录执行
supabase secrets set PDF_API_KEY=your_api_key_here
```

**注意：** 将 `your_api_key_here` 替换为您实际的 API Key

**预期输出：**
```
Finished supabase secrets set.
```

**方式 2: 使用 Supabase Dashboard**

1. 访问 https://app.supabase.com
2. 选择您的项目
3. 进入 **Edge Functions** > **submit-assessment**
4. 点击 **Secrets** 标签
5. 添加新的 Secret：
   - Name: `PDF_API_KEY`
   - Value: `your_api_key_here`
6. 点击 **Save**

### 步骤 5: 重新部署 Edge Function

```powershell
# 部署更新的配置
supabase functions deploy submit-assessment
```

**预期输出：**
```
Deploying function submit-assessment...
Bundling submit-assessment
Deploying submit-assessment (project ref: demncbnvfuwibhhnzehz)
✓ Function deployed successfully
```

### 步骤 5: 测试真实 PDF 生成

```powershell
# 运行测试脚本
.\test-pdf-generation.ps1
```

**预期结果：**
- PDF 文件应该是真实的 PDF 格式
- 可以用 Adobe Reader、浏览器等打开
- 包含彩色样式和专业排版

## 验证配置

### 检查 Secret 是否设置成功

```powershell
# 列出所有 Secrets
supabase secrets list
```

**预期输出：**
```
HTML_PDF_API_KEY
SUPABASE_URL
SUPABASE_SERVICE_ROLE_KEY
FEISHU_APP_ID
FEISHU_APP_SECRET
FEISHU_BITABLE_APP_TOKEN
FEISHU_BITABLE_TABLE_ID
WECOM_WEBHOOK_URL
```

### 检查 Edge Function 日志

1. 访问 Supabase Dashboard
2. 进入 **Edge Functions** > **submit-assessment** > **Logs**
3. 提交一次测评
4. 查找日志中的关键信息：

**成功使用 HTML PDF API：**
```
使用 HTML PDF API 生成 PDF...
✓ HTML PDF API 生成成功
✓ PDF 已生成，大小: 156789 bytes
```

**回退到文本 PDF：**
```
使用备用文本 PDF 方案...
✓ PDF 已生成，大小: 1234 bytes
```

### 下载并检查 PDF 文件

1. 完成一次测评
2. 从企业微信通知中点击 PDF 链接
3. 下载文件
4. 用 PDF 阅读器打开（Adobe Reader、浏览器等）

**真实 PDF 特征：**
- ✅ 可以用 PDF 阅读器打开
- ✅ 有彩色标题和分隔线
- ✅ 有网格布局
- ✅ 有专业排版

**文本 PDF 特征：**
- ⚠️ 需要用文本编辑器打开
- ⚠️ 纯文本内容
- ⚠️ 使用 ASCII 字符分隔

## 套餐选择

### Starter 套餐（推荐）

**价格：** $9/月

**包含：**
- 1,000 次 PDF 生成/月
- 无限存储
- 标准支持

**适用场景：**
- 每月评估量 < 1000 次
- 初创团队
- 测试和验证阶段

### Pro 套餐

**价格：** $29/月

**包含：**
- 5,000 次 PDF 生成/月
- 无限存储
- 优先支持
- 自定义水印

**适用场景：**
- 每月评估量 1000-5000 次
- 成长期团队
- 需要更多定制

### Enterprise 套餐

**价格：** 联系销售

**包含：**
- 无限次 PDF 生成
- 专属服务器
- 24/7 支持
- 完全定制

**适用场景：**
- 每月评估量 > 5000 次
- 大型企业
- 需要 SLA 保证

## 成本估算

### 示例 1: 小型团队

**评估量：** 500 次/月

**方案：** Starter 套餐（$9/月）

**总成本：**
- HTML PDF API: $9/月
- Supabase Storage: $0（免费额度）
- **合计：** $9/月

### 示例 2: 中型团队

**评估量：** 3000 次/月

**方案：** Pro 套餐（$29/月）

**总成本：**
- HTML PDF API: $29/月
- Supabase Storage: $0（免费额度）
- **合计：** $29/月

### 示例 3: 大型企业

**评估量：** 10000 次/月

**方案：** Enterprise 套餐（定制）

**总成本：**
- HTML PDF API: 联系销售
- Supabase Pro: $25/月（更大存储）
- **合计：** 根据需求定制

## 免费试用

HTML PDF API 通常提供免费试用：

**试用内容：**
- 100-500 次免费生成
- 完整功能访问
- 7-14 天试用期

**如何获取：**
1. 注册账号时自动激活
2. 或在 Dashboard 中申请试用

**试用期间：**
- 可以充分测试功能
- 验证 PDF 质量
- 评估是否值得付费

## 常见问题

### Q1: 必须配置 PDF API 吗？

**答：** 不是必须的。

- **不配置：** 使用免费的文本 PDF（当前方案）
- **配置后：** 使用真实的专业 PDF

根据您的需求和预算选择。

### Q2: 配置后可以取消吗？

**答：** 可以。

```powershell
# 删除 Secret
supabase secrets unset HTML_PDF_API_KEY

# 重新部署
supabase functions deploy submit-assessment
```

系统会自动回退到免费的文本 PDF 方案。

### Q3: API Key 会过期吗？

**答：** 不会自动过期，但：

- 如果停止付费，API 会被禁用
- 可以在 Dashboard 中手动重新生成 Key
- 建议定期更换 Key 以提高安全性

### Q4: 如何更换 API Key？

```powershell
# 1. 在 HTML PDF API Dashboard 中生成新 Key
# 2. 更新 Supabase Secret
supabase secrets set HTML_PDF_API_KEY=new_api_key_here

# 3. 重新部署
supabase functions deploy submit-assessment
```

### Q5: 配置错误会怎样？

**答：** 系统会自动回退到文本 PDF。

Edge Function 日志会显示：
```
HTML PDF API 失败: 401 Unauthorized
使用备用文本 PDF 方案...
```

不会影响用户使用，只是 PDF 格式会是文本格式。

### Q6: 可以使用其他 PDF API 吗？

**答：** 可以，但需要修改代码。

当前支持的 API：
- HTML PDF API（推荐，已集成）

如果要使用其他 API（如 PDFShift、DocRaptor 等）：
1. 修改 `pdf.ts` 中的 `generatePDFFromHTML()` 函数
2. 更新 API 调用逻辑
3. 重新部署

### Q7: 如何监控 API 使用量？

**答：** 在 HTML PDF API Dashboard 中：

1. 登录账号
2. 查看 **Usage** 或 **Analytics** 页面
3. 可以看到：
   - 本月已使用次数
   - 剩余次数
   - 使用趋势图

建议设置用量告警，避免超出限额。

## 故障排查

### 问题 1: API Key 无效

**症状：**
```
HTML PDF API 失败: 401 Unauthorized
```

**解决方案：**
1. 检查 API Key 是否正确复制
2. 确认 API Key 前缀是 `hpapi_`
3. 在 HTML PDF API Dashboard 中验证 Key 状态
4. 如果 Key 过期，重新生成

### 问题 2: 超出使用限额

**症状：**
```
HTML PDF API 失败: 429 Too Many Requests
```

**解决方案：**
1. 检查当月使用量
2. 升级到更高套餐
3. 或等待下月重置
4. 临时回退到文本 PDF

### 问题 3: API 响应超时

**症状：**
```
HTML PDF API 失败: Request timeout
```

**解决方案：**
1. 检查网络连接
2. 简化 HTML 模板（减少内容）
3. 联系 HTML PDF API 支持
4. 临时使用文本 PDF

### 问题 4: PDF 样式不正确

**症状：**
- PDF 生成成功
- 但样式显示异常

**解决方案：**
1. 检查 HTML 模板中的 CSS
2. 确认使用的字体可用
3. 测试不同的浏览器打开
4. 修改 `generateHTMLReport()` 函数

## 配置检查清单

部署前检查：

- [ ] 已注册 HTML PDF API 账号
- [ ] 已获取 API Key
- [ ] 已复制完整的 API Key（包含 `hpapi_` 前缀）
- [ ] 已选择合适的套餐
- [ ] 已设置 Supabase Secret
- [ ] 已重新部署 Edge Function

部署后验证：

- [ ] `supabase secrets list` 显示 `HTML_PDF_API_KEY`
- [ ] 测试脚本运行成功
- [ ] Edge Function 日志显示 "HTML PDF API 生成成功"
- [ ] 下载的 PDF 可以用 PDF 阅读器打开
- [ ] PDF 包含彩色样式和专业排版
- [ ] 企业微信通知包含 PDF 链接

## 下一步

### 立即配置（如果需要专业 PDF）

```powershell
# 1. 注册并获取 API Key
# 访问 https://htmlpdfapi.com/

# 2. 配置 Secret
supabase secrets set HTML_PDF_API_KEY=your_api_key_here

# 3. 重新部署
supabase functions deploy submit-assessment

# 4. 测试
.\test-pdf-generation.ps1
```

### 暂不配置（继续使用免费方案）

```powershell
# 直接部署当前代码
supabase functions deploy submit-assessment

# 测试
.\test-pdf-generation.ps1
```

系统会自动使用免费的文本 PDF 方案。

## 相关文档

- `PDF_GENERATION_DEPLOY.md` - 完整部署指南
- `PDF_切换完成说明.md` - 功能说明
- `PDF_FEATURE_GUIDE.md` - 功能详细指南
- `test-pdf-generation.ps1` - 测试脚本

## 总结

**配置 PDF API 的好处：**
- ✅ 真实 PDF 格式
- ✅ 专业排版和配色
- ✅ 更好的用户体验
- ✅ 德湃品牌展示

**不配置的好处：**
- ✅ 零成本
- ✅ 零配置
- ✅ 立即可用
- ✅ 包含所有信息

**建议：**
- 测试阶段：使用免费方案
- 生产环境：根据预算和需求选择

**现在就开始：**
```powershell
# 访问注册页面
start https://htmlpdfapi.com/
```
