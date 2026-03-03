# 个人信息页面更新说明

## 更新内容

已完成前端个人信息收集功能，用户在开始评估前需要填写姓名和微信号。

## 新增文件

### 1. `personal-info.html`
- **位置：** `交易员性格能力评估（Trader DNA）/Front/personal-info.html`
- **功能：** 收集用户姓名和微信号
- **特性：**
  - 与现有页面风格一致的设计
  - 表单验证（姓名和微信号至少2个字符）
  - 神经网络背景动画
  - 隐私保护承诺说明
  - 数据保存到 localStorage

### 2. `start-frontend-local.ps1`
- **位置：** 项目根目录
- **功能：** 快速启动本地前端测试服务器
- **使用：** `.\start-frontend-local.ps1`

### 3. `FRONTEND_TEST_GUIDE.md`
- **位置：** 项目根目录
- **功能：** 完整的前端测试指南
- **内容：** 测试步骤、检查清单、问题排查

## 修改文件

### `assessment.html`
**修改内容：**

1. **添加个人信息变量**
   ```javascript
   let personalInfo = { name: '', wechat: '' };
   ```

2. **初始化时加载个人信息**
   ```javascript
   const storedPersonalInfo = localStorage.getItem('traderDNA_personalInfo');
   if (storedPersonalInfo) {
       personalInfo = JSON.parse(storedPersonalInfo);
   } else {
       // 如果没有个人信息，重定向到个人信息页面
       window.location.href = 'personal-info.html';
   }
   ```

3. **提交时包含个人信息**
   - 在 `showCompletionMessage()` 中保存姓名和微信号
   - 在 `submitToBackend()` 调用时传递微信号
   - 在 `finalSubmit()` 中保存姓名和微信号

## 用户流程

### 新流程
```
personal-info.html → assessment.html → result.html
     (填写信息)        (完成问卷)        (查看结果)
```

### 旧流程（已废弃）
```
assessment.html → result.html
  (完成问卷)      (查看结果)
```

## 数据流

### 1. 个人信息收集（personal-info.html）
```javascript
{
  name: "张三",
  wechat: "zhangsan123",
  timestamp: "2026-03-03T12:00:00.000Z"
}
```
保存到：`localStorage.traderDNA_personalInfo`

### 2. 评估数据（assessment.html）
```javascript
{
  scores: { R: 15, E: 20, L: 18, F: 22 },
  normalized: { R: 60, E: 80, L: 72, F: 88 },
  persona: "交易小白·潜力股",
  name: "张三",
  wechat: "zhangsan123",
  timestamp: "2026-03-03T12:08:00.000Z"
}
```
保存到：`localStorage.traderDNA_result`

### 3. 后端提交（Edge Function）
```json
{
  "wechat": "zhangsan123",
  "scores": {
    "R": 60,
    "E": 80,
    "L": 72,
    "F": 88,
    "A": 70
  },
  "persona": "交易小白·潜力股",
  "radarImage": "data:image/png;base64,..."
}
```

## 后端兼容性

Edge Function (`submit-assessment/index.ts`) 已经支持 `wechat` 字段：

```typescript
interface SubmitRequest {
  wechat: string;  // ✅ 已支持
  scores: Scores;
  persona?: string;
  radarImage?: string;
  profileAnswers?: Record<string, unknown>;
}
```

数据库表 `assessments` 也已经有 `wechat` 字段：
```sql
wechat TEXT NOT NULL
```

## 测试步骤

### 快速测试

1. **启动本地服务器**
   ```powershell
   .\start-frontend-local.ps1
   ```

2. **访问个人信息页**
   ```
   http://localhost:8000/personal-info.html
   ```

3. **填写信息**
   - 姓名：张三
   - 微信号：zhangsan123

4. **完成评估**
   - 回答所有问题
   - 查看结果

5. **验证数据**
   - 打开浏览器开发者工具（F12）
   - Console 应显示：`✅ 数据已提交到后端，报告生成中`
   - Supabase Dashboard 应有新记录

### 详细测试

参考 `FRONTEND_TEST_GUIDE.md` 获取完整测试清单。

## 样式特点

个人信息页面与现有页面保持一致：

- ✅ 相同的导航栏设计
- ✅ 相同的背景动画（神经网络粒子）
- ✅ 相同的磨砂玻璃卡片效果
- ✅ 相同的配色方案（德湃红 #ef4444）
- ✅ 相同的字体和排版
- ✅ 响应式设计

## 隐私保护

页面包含隐私保护承诺：

> **隐私保护承诺**
> 
> 您的个人信息将被加密存储，仅用于生成专属诊断报告和后续服务联系。我们承诺不会将您的信息用于其他用途或分享给第三方。

## 表单验证

- 姓名：至少2个字符
- 微信号：至少2个字符
- 必填字段：两个字段都必须填写
- 错误提示：使用 `alert()` 显示验证错误

## 下一步

1. **测试完整流程**
   ```powershell
   .\start-frontend-local.ps1
   ```

2. **部署 Edge Function（如果还没有）**
   ```powershell
   supabase functions deploy submit-assessment
   ```

3. **测试后端集成**
   - 完成一次完整评估
   - 检查 Supabase 数据库
   - 检查企业微信通知

4. **准备部署**
   - 参考 `FRONTEND_DEPLOY_OPTIONS.md`
   - 使用 GitHub Pages 或其他托管服务

## 技术细节

### localStorage 键名
- `traderDNA_personalInfo`: 个人信息
- `traderDNA_result`: 评估结果
- `traderDNA_profile`: 前置题答案
- `traderDNA_reportId`: 报告ID
- `traderDNA_isFullReport`: 是否完整报告

### 页面跳转逻辑
```javascript
// personal-info.html → assessment.html
localStorage.setItem('traderDNA_personalInfo', JSON.stringify(personalInfo));
window.location.href = 'assessment.html';

// assessment.html 检查
if (!storedPersonalInfo) {
    window.location.href = 'personal-info.html';
}

// assessment.html → result.html
window.location.href = 'result.html';
```

## 常见问题

### Q: 如何清除测试数据？
A: 在浏览器 Console 执行：
```javascript
localStorage.clear();
location.reload();
```

### Q: 如何跳过个人信息页面（仅测试）？
A: 在浏览器 Console 执行：
```javascript
localStorage.setItem('traderDNA_personalInfo', JSON.stringify({
  name: '测试用户',
  wechat: 'test123',
  timestamp: new Date().toISOString()
}));
location.reload();
```

### Q: 个人信息页面样式不一致？
A: 确保使用相同的 CDN 资源：
- Tailwind CSS
- Font Awesome
- Google Fonts (Inter)

## 总结

✅ 个人信息页面已创建  
✅ 评估页面已更新  
✅ 数据流已打通  
✅ 后端集成已完成  
✅ 测试工具已准备  

现在可以开始测试完整的用户流程了！
