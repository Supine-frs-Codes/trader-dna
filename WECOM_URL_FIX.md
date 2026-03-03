# ⚠️ 企业微信 Webhook URL 配置错误修正

## 🔍 发现的问题

你当前配置的 URL 是：
```
https://work.weixin.qq.com/wework_admin/common/openBotProfile/...
```

这是**机器人配置页面的 URL**，不是 webhook URL！

## ✅ 正确的 Webhook URL 格式

正确的 webhook URL 应该是：
```
https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

关键特征：
- ✓ 域名是 `qyapi.weixin.qq.com`（不是 work.weixin.qq.com）
- ✓ 路径是 `/cgi-bin/webhook/send`
- ✓ 包含 `?key=` 参数
- ✓ key 是一个长字符串（通常包含字母、数字和连字符）

## 📱 如何获取正确的 Webhook URL

### 方法 1: 在机器人详情页查看

1. 打开企业微信群聊
2. 点击右上角 "..." → "智能机器人"
3. 找到你创建的机器人，点击进入详情
4. 在详情页面会显示 **"Webhook 地址"** 或 **"机器人 webhook 地址"**
5. 复制这个地址（应该以 `https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=` 开头）

### 方法 2: 重新创建机器人

如果找不到 webhook 地址，可以重新创建：

1. 打开企业微信群聊
2. 点击右上角 "..." → "智能机器人"
3. 点击 "添加机器人"
4. 输入机器人名称（例如：`Trader DNA 测评通知`）
5. 创建成功后，会立即显示 webhook 地址
6. **立即复制这个地址**（关闭后可能不容易再找到）

### 方法 3: 查看已有机器人

电脑端：
1. 打开企业微信群聊
2. 点击右上角 "..." → "智能机器人"
3. 点击已创建的机器人
4. 在弹出的详情中查看 "Webhook 地址"

手机端：
1. 打开企业微信群聊
2. 点击右上角 "..." → "智能机器人"
3. 点击机器人名称
4. 查看 "Webhook 地址"

## 🔧 修正步骤

### 步骤 1: 获取正确的 Webhook URL

按照上面的方法获取正确的 webhook URL。

### 步骤 2: 更新 .env 文件

编辑项目根目录的 `.env` 文件，将 `WECOM_WEBHOOK_URL` 修改为正确的值：

```env
# --- 3. 企业微信集成配置 (可选) ---
# 智能机器人 Webhook URL
WECOM_WEBHOOK_URL=https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=你的key
```

**示例**（注意：这只是示例格式，不是真实的 key）：
```env
WECOM_WEBHOOK_URL=https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=693a91f6-7aoc-4bc4-97a0-0ec2sifa5aaa
```

### 步骤 3: 测试配置

保存 `.env` 文件后，运行测试脚本：

```powershell
.\test-wecom.ps1
```

选择选项 1（发送简单文本消息），如果配置正确，群里会收到测试消息。

## 🎯 快速验证

你可以用这个命令快速测试 webhook URL 是否正确：

```powershell
$webhookUrl = "你的webhook地址"

$body = @{
    msgtype = "text"
    text = @{
        content = "测试消息"
    }
} | ConvertTo-Json

Invoke-WebRequest -Uri $webhookUrl -Method POST -Body $body -ContentType "application/json"
```

如果返回 `{"errcode":0,"errmsg":"ok"}`，说明配置正确。

## ❓ 常见问题

### Q: 我找不到 webhook 地址在哪里？

A: 在机器人详情页面，通常会有一个标题为 "Webhook 地址" 或 "机器人 webhook 地址" 的区域，下面就是完整的 URL。如果实在找不到，建议重新创建一个机器人。

### Q: 我复制的地址很短，不像示例那么长？

A: 那可能不是 webhook URL。正确的 webhook URL 通常很长，包含完整的 key 参数。

### Q: 创建机器人后没有显示 webhook 地址？

A: 创建成功后应该会立即显示。如果没有，尝试：
1. 点击机器人名称进入详情
2. 或者删除后重新创建
3. 确保企业微信版本是最新的

### Q: 我的 URL 是 work.weixin.qq.com 开头的？

A: 那是管理后台的 URL，不是 webhook URL。webhook URL 必须是 `qyapi.weixin.qq.com` 开头。

## 📸 参考截图位置

webhook 地址通常显示在：
- 机器人创建成功页面（最明显）
- 机器人详情页面
- 机器人配置页面

位置特征：
- 有明确的 "Webhook 地址" 或 "Webhook URL" 标签
- 地址很长，包含 key 参数
- 通常有一个复制按钮

## 🔒 安全提醒

获取到正确的 webhook URL 后：
- ✓ 立即保存到 `.env` 文件
- ✓ 不要分享到公开场所
- ✓ 不要提交到 git 仓库
- ✓ 定期检查使用情况

## 📞 需要帮助？

如果按照以上步骤仍然无法获取正确的 webhook URL：
1. 确认企业微信版本是否最新
2. 尝试在不同设备（电脑/手机）上查看
3. 联系企业微信管理员确认权限
4. 查看企业微信官方文档

---

修正配置后，运行 `.\test-wecom.ps1` 测试是否成功！
