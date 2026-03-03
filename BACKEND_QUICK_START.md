# 🚀 后端测试快速开始

## 第一次使用？

### 步骤 1: 配置环境变量

```powershell
.\setup-backend.ps1
```

按照向导输入你的 Supabase 配置信息。

### 步骤 2: 确保后端已部署

在 Supabase Dashboard 检查：
- ✓ 数据库表 `assessments` 已创建
- ✓ Edge Function `submit-assessment` 已部署

### 步骤 3: 运行测试

```powershell
.\test-backend.ps1
```

选择一个测试场景，查看结果。

---

## 快速测试命令

```powershell
# 配置环境
.\setup-backend.ps1

# 运行单元测试
cd supabase
npm test

# 运行 API 集成测试
.\test-backend.ps1

# 查看测试数据
# 访问 https://app.supabase.com > Table Editor > assessments
```

---

## 测试场景速查

| 场景 | 分数条件 | 预期画像 |
|------|---------|---------|
| 1 | E≥80 && R≥70 | 无情交易机器 |
| 2 | L≥80 && E<30 | 交易理论大师 |
| 3 | E<0 \|\| R<30 | 多巴胺枪手 |
| 4 | F≥85 && L≥70 | 无效努力老黄牛 |
| 5 | 其他 | 交易小白·潜力股 |

---

## 常见问题

**Q: 配置向导找不到 Supabase 信息？**  
A: 登录 https://app.supabase.com > 选择项目 > Settings > API

**Q: 测试失败，提示 "服务器配置错误"？**  
A: 检查 Edge Function 是否已部署，环境变量是否配置

**Q: 数据库插入失败？**  
A: 检查数据库表是否已创建，运行 migration 脚本

**Q: 第三方集成失败？**  
A: 这是正常的，如果没有配置飞书/企业微信，集成会失败但不影响核心功能

---

## 详细文档

- [完整后端测试指南](./BACKEND_TEST.md)
- [本地调试指南](./LOCAL_DEBUG.md)
- [部署指南](./DEPLOYMENT.md)
