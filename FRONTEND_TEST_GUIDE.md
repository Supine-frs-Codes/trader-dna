# 前端测试指南

## 概述

本指南帮助您测试德湃交易员 DNA 测评系统的前端功能，包括个人信息收集、问卷评估和结果展示。

## 前置条件

1. ✅ Supabase 项目已配置（URL 和 Anon Key）
2. ✅ Edge Function 已部署（submit-assessment）
3. ✅ 数据库表已创建（assessments）
4. ✅ 前端配置已更新（config.js）

## 测试流程

### 方式一：使用 Python HTTP 服务器（推荐）

```powershell
# 启动本地服务器
.\start-frontend-local.ps1
```

服务器将在 `http://localhost:8000` 启动

### 方式二：使用 VS Code Live Server

1. 安装 VS Code 扩展：Live Server
2. 右键点击 `personal-info.html`
3. 选择 "Open with Live Server"

### 方式三：使用 Node.js http-server

```powershell
# 安装 http-server（如果未安装）
npm install -g http-server

# 启动服务器
cd "交易员性格能力评估（Trader DNA）\Front"
http-server -p 8000
```

## 测试步骤

### 1. 个人信息页面测试

访问：`http://localhost:8000/personal-info.html`

**测试项目：**

- [ ] 页面正常加载，背景动画运行
- [ ] 输入姓名（至少2个字符）
- [ ] 输入微信号（至少2个字符）
- [ ] 点击"开始测评"按钮
- [ ] 验证：如果输入无效，显示错误提示
- [ ] 验证：输入有效后，跳转到 assessment.html

**预期结果：**
- 个人信息保存到 localStorage（key: `traderDNA_personalInfo`）
- 自动跳转到评估页面

### 2. 评估问卷页面测试

访问：`http://localhost:8000/assessment.html`

**测试项目：**

- [ ] 如果没有个人信息，自动重定向到 personal-info.html
- [ ] 页面正常加载，显示第一题
- [ ] 前5题（P1-P5）：交易基因扫描
  - 进度条显示金色
  - 维度标签显示"交易基因扫描"
  - 没有"跳过"按钮
- [ ] 后20题（1-20）：深度测评
  - 进度条显示红色
  - 维度标签显示对应维度（R/E/L/F）
  - 显示"跳过"按钮
- [ ] 选择答案后，自动进入下一题
- [ ] 完成所有题目后，显示 Loading 动画
- [ ] Loading 完成后，显示结果预览和解锁提示

**预期结果：**
- 答案保存到 localStorage
- 自动计算 R、E、L、F 分数
- 判定画像类型
- 调用后端 API 提交数据（包含姓名和微信号）

### 3. 结果页面测试

访问：`http://localhost:8000/result.html`

**测试项目：**

- [ ] 页面正常加载
- [ ] 显示画像类型（如"交易小白·潜力股"）
- [ ] 显示五维雷达图
- [ ] 显示各维度分数（R、E、L、F、A）
- [ ] 显示 AI 深度诊断（流式打字效果）
- [ ] 显示系统致命漏洞
- [ ] 显示系统优化路径
- [ ] 显示添加助理的 CTA 按钮

**预期结果：**
- 从 localStorage 读取评估结果
- 正确渲染雷达图
- 所有内容正确显示

## 后端集成测试

### 检查数据提交

1. 完成完整测评流程
2. 打开浏览器开发者工具（F12）
3. 查看 Console 标签页
4. 应该看到：
   ```
   ✅ 数据已提交到后端，报告生成中
   Report ID: YYYYMMDD-XXXXXX
   ```

### 检查数据库记录

1. 登录 Supabase Dashboard
2. 进入 Table Editor
3. 选择 `assessments` 表
4. 查看最新记录：
   - `wechat`: 应该是您输入的微信号
   - `persona`: 应该是判定的画像类型
   - `scores_r`, `scores_e`, `scores_l`, `scores_f`, `scores_a`: 应该是计算的分数
   - `feishu_synced`: 飞书同步状态
   - `wecom_notified`: 企业微信通知状态

### 检查企业微信通知

如果配置了企业微信 Webhook：
- 检查企业微信群是否收到通知
- 通知应包含：
  - 用户微信号
  - 画像类型
  - 各维度分数
  - 核心痛点
  - 销售策略

## 常见问题排查

### 问题1：页面无法加载

**原因：** 服务器未启动或端口被占用

**解决：**
```powershell
# 检查端口占用
netstat -ano | findstr :8000

# 使用其他端口
python -m http.server 8001
```

### 问题2：提交失败（404错误）

**原因：** Edge Function 未部署

**解决：**
```powershell
# 部署 Edge Function
supabase functions deploy submit-assessment
```

### 问题3：CORS 错误

**原因：** Edge Function CORS 配置问题

**解决：**
- 检查 `supabase/functions/submit-assessment/index.ts` 中的 CORS 头配置
- 确保包含 `Access-Control-Allow-Origin: *`

### 问题4：个人信息未传递

**原因：** localStorage 未正确保存或读取

**解决：**
1. 打开浏览器开发者工具
2. 进入 Application > Local Storage
3. 检查 `traderDNA_personalInfo` 是否存在
4. 如果不存在，清除所有 localStorage 并重新开始

## 清除测试数据

```javascript
// 在浏览器 Console 中执行
localStorage.clear();
location.reload();
```

## 测试检查清单

### 功能测试
- [ ] 个人信息页面正常工作
- [ ] 评估问卷正常工作
- [ ] 结果页面正常显示
- [ ] 数据正确提交到后端
- [ ] 数据库记录正确创建

### UI/UX 测试
- [ ] 背景动画流畅
- [ ] 页面响应式设计正常
- [ ] 按钮交互效果正常
- [ ] 表单验证正常
- [ ] 错误提示清晰

### 集成测试
- [ ] 前后端数据传递正确
- [ ] 企业微信通知发送成功
- [ ] 飞书同步成功（如果配置）

## 下一步

测试完成后，您可以：

1. **部署到 GitHub Pages**
   - 参考 `FRONTEND_DEPLOY_OPTIONS.md`
   - 使用 GitHub Actions 自动部署

2. **优化性能**
   - 压缩图片资源
   - 使用 CDN 加速

3. **添加更多功能**
   - 报告下载功能
   - 历史记录查看
   - 分享功能

## 技术支持

如果遇到问题：
1. 检查浏览器 Console 错误信息
2. 检查 Supabase Edge Function 日志
3. 查看 `DEBUG_SUMMARY.md` 获取更多调试信息
