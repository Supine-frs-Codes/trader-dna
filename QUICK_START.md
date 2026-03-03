# 🚀 快速开始调试

## 最简单的方式：前端调试

```powershell
# 1. 启动前端服务器
.\start-frontend.ps1

# 2. 浏览器会自动打开 http://localhost:8080
```

就这么简单！

## 配置后端连接（可选）

如果需要测试完整功能，编辑 `交易员性格能力评估（Trader DNA）/Front/config.js`：

```javascript
const APP_CONFIG = {
  supabaseUrl: 'https://你的项目.supabase.co',
  supabaseAnonKey: '你的匿名密钥',
  // ...
};
```

在 [Supabase Dashboard](https://app.supabase.com) > Settings > API 获取这些值。

## 运行后端测试

```powershell
cd supabase
npm test
```

## 页面导航

- **测评问卷**: http://localhost:8080/assessment.html
- **结果展示**: http://localhost:8080/result.html  
- **示例页面**: http://localhost:8080/sample.html

## 调试技巧

1. 打开浏览器开发者工具（F12）
2. 查看 Console 标签页的日志
3. 查看 Network 标签页的 API 请求
4. 在 Application 标签页查看 LocalStorage

## 需要帮助？

查看完整文档：
- `LOCAL_DEBUG.md` - 详细调试指南
- `DEPLOYMENT.md` - 部署指南
- `.kiro/steering/` - 项目规范和架构

## 常见问题

**Q: 提交测评时报错？**  
A: 检查 `config.js` 是否配置了正确的 Supabase URL 和密钥

**Q: 需要安装 Supabase CLI 吗？**  
A: 前端调试不需要，只有本地运行后端才需要

**Q: 如何查看数据库？**  
A: 登录 [Supabase Dashboard](https://app.supabase.com) > Table Editor
