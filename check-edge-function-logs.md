# 查看 Edge Function 日志

由于无法通过命令行直接查看 Supabase Edge Function 日志，请按以下步骤手动查看：

## 步骤

1. **打开 Supabase Dashboard**
   ```
   https://supabase.com/dashboard/project/demncbnvfuwibhhnzehz/functions
   ```

2. **选择 submit-assessment 函数**
   - 点击 `submit-assessment` 函数

3. **查看日志**
   - 点击 **Logs** 标签
   - 查找最近的日志记录

4. **查找关键信息**

   查找以下日志内容：

   **成功使用 PDFShift API：**
   ```
   ========================================
   使用 PDF API 生成真实 PDF...
   API Key 长度: XX 字符
   发送请求到 PDFShift API...
   HTML 长度: XXXX 字符
   PDFShift API 响应状态: 200
   ✓ PDFShift API 生成成功，PDF 大小: XXXXX bytes
   ========================================
   ```

   **PDFShift API 失败：**
   ```
   ❌ PDFShift API 失败:
      状态码: 401/403/500
      错误信息: ...
   ========================================
   ```

   **未配置 API Key：**
   ```
   未配置 PDF_API_KEY，将使用备用文本 PDF
   ```

   **调用异常：**
   ```
   ❌ PDFShift API 调用异常: ...
      错误详情: ...
   ========================================
   ```

## 常见错误及解决方案

### 错误 1: 401 Unauthorized

**原因：** API Key 无效或格式错误

**解决方案：**
```powershell
# 1. 检查 API Key 是否正确
.\supabase.exe secrets list

# 2. 重新设置 API Key
.\supabase.exe secrets set PDF_API_KEY=your_correct_api_key

# 3. 重新部署
.\supabase.exe functions deploy submit-assessment
```

### 错误 2: 403 Forbidden

**原因：** API Key 有效但权限不足，或超出使用限额

**解决方案：**
1. 登录 PDFShift Dashboard 检查使用量
2. 确认账号状态是否正常
3. 检查是否超出免费额度

### 错误 3: btoa is not defined

**原因：** Deno 环境中 btoa 函数不可用

**解决方案：** 已在代码中修复，使用 TextEncoder 进行编码

### 错误 4: 未配置 PDF_API_KEY

**原因：** Secret 未正确设置

**解决方案：**
```powershell
# 设置 Secret
.\supabase.exe secrets set PDF_API_KEY=your_api_key

# 验证
.\supabase.exe secrets list
```

## 下一步

根据日志中的错误信息：

1. **如果是 401/403 错误**
   - 检查 API Key 是否正确
   - 登录 PDFShift 验证账号状态

2. **如果是网络错误**
   - 检查 Supabase Edge Function 的网络连接
   - 可能需要联系 Supabase 支持

3. **如果是其他错误**
   - 将完整的错误信息发送给我
   - 我会帮您分析和解决

## 临时解决方案

如果 PDFShift API 持续失败，可以：

1. **使用免费文本 PDF**
   ```powershell
   # 删除 API Key
   .\supabase.exe secrets unset PDF_API_KEY
   
   # 重新部署
   .\supabase.exe functions deploy submit-assessment
   ```

2. **尝试其他 PDF 服务**
   - API2PDF
   - PDFLayer
   - HTML2PDF Rocket

请查看日志后告诉我具体的错误信息，我会帮您解决！
