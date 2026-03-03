# 企业微信"群机器人"更名说明

## 📢 重要更新

企业微信在最新版本中将"群机器人"功能更名为"智能机器人"。

## ✅ 好消息

**无需修改任何代码！** webhook API 完全向后兼容。

## 🔄 界面变化对照

| 旧版本名称 | 新版本名称 | 说明 |
|-----------|-----------|------|
| 群机器人 | 智能机器人 | 仅界面名称变化 |
| 添加群机器人 | 添加智能机器人 | 功能完全相同 |
| 群机器人详情 | 智能机器人详情 | webhook URL 获取方式相同 |

## 📱 如何添加（更新后的步骤）

### 电脑端

1. 打开企业微信群聊
2. 点击右上角 "..." 
3. 找到 **"智能机器人"**（原"群机器人"）
4. 点击 "添加机器人"
5. 输入名称，获取 webhook URL

### 手机端

1. 打开企业微信群聊
2. 点击右上角 "..."
3. 向下滚动找到 **"智能机器人"**
4. 点击 "添加机器人"
5. 输入名称，获取 webhook URL

## 🔗 Webhook URL 格式

**完全不变**，仍然是：
```
https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

## 💻 代码兼容性

### ✅ 无需修改

Trader DNA 系统的企业微信集成代码**无需任何修改**：

- ✅ webhook URL 格式相同
- ✅ API 端点相同
- ✅ 消息格式相同
- ✅ 所有功能正常工作

### 当前实现

```typescript
// supabase/functions/submit-assessment/wecom.ts
// 代码完全兼容，无需修改

export async function notifyWeCom(data: NotificationData): Promise<boolean> {
  const webhookUrl = Deno.env.get("WECOM_WEBHOOK_URL");
  
  if (!webhookUrl) {
    console.warn("企业微信 Webhook URL 未配置，跳过通知");
    return false;
  }

  try {
    const message = buildWeComMessage(data);
    return await sendNotification(webhookUrl, message);
  } catch (error) {
    console.error("企业微信通知失败:", error);
    return false;
  }
}
```

## 📊 功能对比

| 功能 | 群机器人（旧） | 智能机器人（新） | 变化 |
|------|--------------|----------------|------|
| Webhook URL | ✓ | ✓ | 无变化 |
| 消息类型 | 8 种 | 8 种 | 无变化 |
| 频率限制 | 20条/分钟 | 20条/分钟 | 无变化 |
| API 端点 | qyapi.weixin.qq.com | qyapi.weixin.qq.com | 无变化 |
| 文件上传 | ✓ | ✓ | 无变化 |
| 模板卡片 | ✓ | ✓ | 无变化 |

## 🎯 对 Trader DNA 的影响

### 影响评估

**零影响** - 仅界面名称变化，所有功能正常。

### 需要做什么？

**什么都不需要做！**

- ❌ 不需要修改代码
- ❌ 不需要更新配置
- ❌ 不需要重新部署
- ✅ 现有 webhook URL 继续有效
- ✅ 所有功能正常工作

### 新用户配置

新用户按照更新后的文档配置即可：
1. 查看 `WECOM_WEBHOOK_GUIDE.md`（已更新）
2. 在企业微信中找到"智能机器人"
3. 获取 webhook URL
4. 配置到 `.env` 文件

## 📚 更新的文档

以下文档已更新，说明了名称变化：

- ✅ `WECOM_WEBHOOK_GUIDE.md` - 添加了智能机器人说明
- ✅ `WECOM_API_UPDATE.md` - 更新了功能名称
- ✅ `WECOM_NAMING_UPDATE.md` - 本文档（新建）

## ❓ 常见问题

### Q: 我的旧 webhook URL 还能用吗？

A: **能用！** 完全向后兼容，无需更换。

### Q: 需要重新创建机器人吗？

A: **不需要！** 现有机器人继续正常工作。

### Q: 代码需要修改吗？

A: **不需要！** API 完全相同，代码无需修改。

### Q: 为什么我看到的还是"群机器人"？

A: 可能你的企业微信版本较旧，更新到最新版本即可。但即使不更新，功能也完全正常。

### Q: 新旧版本的机器人可以共存吗？

A: 这不是新旧版本的问题，只是名称变化。所有机器人都是同一种，只是界面显示名称不同。

## 🔒 安全提醒

无论叫"群机器人"还是"智能机器人"，安全建议不变：

- ✓ 保护好 webhook URL
- ✓ 不要公开分享
- ✓ 定期检查使用情况
- ✓ 怀疑泄露时立即重新创建

## 📞 需要帮助？

如果遇到问题：
1. 确认企业微信版本是否最新
2. 查看 `WECOM_WEBHOOK_GUIDE.md` 获取详细配置步骤
3. 运行 `.\test-backend.ps1` 测试集成是否正常

---

## 总结

企业微信"群机器人"更名为"智能机器人"是一个**纯界面变化**，对 Trader DNA 系统**零影响**。

- ✅ 代码无需修改
- ✅ 配置无需更改
- ✅ 功能完全正常
- ✅ 文档已更新

继续使用即可！
