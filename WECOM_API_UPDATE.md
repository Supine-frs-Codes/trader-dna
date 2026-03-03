# 企业微信 API 最新更新说明

本文档总结企业微信智能机器人（原群机器人）API 的最新变化（2024-2025），以及 Trader DNA 系统的实现情况。

> **📢 重要说明**  
> 企业微信已将"群机器人"更名为"智能机器人"，但 webhook API 完全向后兼容，无需修改代码。

## 📋 官方文档来源

- 官方文档：https://developer.work.weixin.qq.com/document/path/91770
- 更新时间：2024-2025
- 文档版本：最新
- 功能名称：智能机器人（原群机器人）

---

## 🆕 主要更新内容

### 1. 新增消息类型

企业微信群机器人现在支持 **8 种消息类型**：

| 类型 | 说明 | 最大长度 | 特殊限制 |
|------|------|---------|---------|
| text | 纯文本，支持 @成员 | 2048 字节 | - |
| markdown | Markdown 格式 | 4096 字节 | 支持字体颜色、@成员 |
| **markdown_v2** | 增强版 Markdown | 4096 字节 | 需客户端 4.1.36+，不支持 @成员 |
| image | 图片（base64） | 2M | 仅 JPG/PNG |
| news | 图文消息 | 1-8 条 | - |
| file | 文件附件 | 20M | 需先上传获取 media_id |
| voice | 语音消息 | 2M, 60s | 仅 AMR 格式 |
| **template_card** | 模板卡片 | - | 支持交互式卡片 |

**新增类型**：
- `markdown_v2` - 支持表格、代码块、多级列表等
- `template_card` - 支持文本通知和图文展示两种模板

### 2. markdown_v2 新特性

相比传统 markdown，markdown_v2 支持：

✓ **表格**
```markdown
| 姓名 | 尺寸 | 地址 |
| :----- | :----: | -------: |
| 张三 | S | 广州 |
| 李四 | L | 深圳 |
```

✓ **代码块**
```markdown
`行内代码`

```
独立代码块
```
```

✓ **多级列表**
```markdown
- 无序列表 1
  - 无序列表 1.1
  - 无序列表 1.2
1. 有序列表 1
2. 有序列表 2
```

✓ **多级引用**
```markdown
>一级引用
>>二级引用
>>>三级引用
```

✓ **图片链接**
```markdown
![图片描述](https://example.com/image.png)
```

✓ **分割线**
```markdown
---
```

**限制**：
- ❌ 不支持字体颜色（`<font color="warning">`）
- ❌ 不支持 @成员语法
- ⚠️ 需要客户端版本 4.1.36+（安卓 4.1.38+）
- ⚠️ 旧版本客户端会显示为纯文本

### 3. 模板卡片类型

企业微信新增了两种模板卡片：

#### 文本通知模板卡片 (text_notice)

适用场景：通知、提醒、数据展示

特性：
- 支持来源标识
- 支持关键数据高亮
- 支持引用区域
- 支持跳转链接/小程序
- 支持横向内容列表

#### 图文展示模板卡片 (news_notice)

适用场景：图文内容、活动推广

特性：
- 支持大图展示
- 支持左图右文布局
- 支持垂直内容列表
- 支持跳转链接/小程序

### 4. 文件上传接口

发送文件或语音消息需要先上传获取 media_id：

**接口地址**：
```
POST https://qyapi.weixin.qq.com/cgi-bin/webhook/upload_media?key=KEY&type=TYPE
```

**参数**：
- `key`: webhook URL 中的 key 参数
- `type`: 文件类型（file 或 voice）

**限制**：
- 普通文件：最大 20M
- 语音文件：最大 2M，最长 60s，仅支持 AMR 格式
- media_id 有效期：3 天

**示例**：
```bash
curl -X POST \
  'https://qyapi.weixin.qq.com/cgi-bin/webhook/upload_media?key=YOUR_KEY&type=file' \
  -F 'media=@/path/to/file.pdf'
```

### 5. 频率限制

**官方限制**：
- 每个机器人：**20 条/分钟**
- 超限错误码：45009

**建议**：
- 高频场景做好消息合并
- 实现限流机制
- 批量通知使用队列

---

## 🔍 Trader DNA 当前实现

### 使用的消息类型

当前系统使用 **markdown** 类型（传统版本）：

```typescript
export interface WeComMessage {
  msgtype: "markdown";
  markdown: {
    content: string;
  };
}
```

### 消息格式

```markdown
📊 **新测评完成通知**

**微信号**: test_user
**画像类型**: 无情交易机器
**核心痛点**: 资金规模限制策略发挥
**报告ID**: RPT-1709467890123-ABC123

**五维得分**:
> R(风险耐受): 85 | E(执行力): 90 | L(逻辑深度): 60
> F(专注力): 50 | A(心态韧性): 70

**首攻话术建议**:
> 【首攻话术】您好！看到您的测评结果...
```

### 特殊处理

对于"多巴胺枪手"画像，添加紧急预警：

```markdown
⚠️ **紧急预警 - 新测评完成**

> <font color="warning">⚠️ 爆仓高危画像，请立即跟进！</font>
```

### 实现位置

- 文件：`supabase/functions/submit-assessment/wecom.ts`
- 函数：`buildWeComMessage()` - 构建消息
- 函数：`sendNotification()` - 发送通知
- 函数：`notifyWeCom()` - 完整流程

---

## 💡 升级建议

### 短期（保持兼容）

当前实现使用 markdown 格式，完全符合官方文档，无需修改。

**优点**：
- ✓ 兼容所有客户端版本
- ✓ 支持字体颜色（警告标识）
- ✓ 实现简单稳定

### 中期（可选升级）

如果需要更丰富的格式，可以考虑升级到 **markdown_v2**：

**优点**：
- ✓ 支持表格（可展示更结构化的数据）
- ✓ 支持代码块（可展示格式化的话术）
- ✓ 支持多级列表（更清晰的层级）

**缺点**：
- ❌ 不支持字体颜色（需要移除警告标识）
- ❌ 不支持 @成员
- ⚠️ 需要客户端 4.1.36+

**示例实现**：
```typescript
export interface WeComMessageV2 {
  msgtype: "markdown_v2";
  markdown_v2: {
    content: string;
  };
}

function buildWeComMessageV2(data: NotificationData): WeComMessageV2 {
  const content = `
# 新测评完成通知

## 基本信息
| 项目 | 内容 |
| :--- | :--- |
| 微信号 | ${data.wechat} |
| 画像类型 | ${data.persona} |
| 核心痛点 | ${data.corePain} |

## 五维得分
| 维度 | 分数 |
| :--- | ---: |
| 风险耐受(R) | ${data.scores.R} |
| 执行力(E) | ${data.scores.E} |
| 逻辑深度(L) | ${data.scores.L} |
| 专注力(F) | ${data.scores.F} |
| 心态韧性(A) | ${data.scores.A} |

## 首攻话术
\`\`\`
${data.salesTactics[0]}
\`\`\`

---
报告ID: ${data.reportId}
`;

  return {
    msgtype: "markdown_v2",
    markdown_v2: { content }
  };
}
```

### 长期（高级功能）

如果需要更强的交互性，可以使用 **template_card**：

**优点**：
- ✓ 更丰富的视觉效果
- ✓ 支持按钮和跳转
- ✓ 支持关键数据高亮
- ✓ 支持引用区域

**适用场景**：
- 需要用户点击跳转到详情页
- 需要高亮显示关键指标
- 需要更专业的视觉呈现

**示例**：
```typescript
{
  "msgtype": "template_card",
  "template_card": {
    "card_type": "text_notice",
    "source": {
      "icon_url": "https://your-logo.png",
      "desc": "Trader DNA 测评系统"
    },
    "main_title": {
      "title": "新测评完成",
      "desc": "用户已完成交易员 DNA 测评"
    },
    "emphasis_content": {
      "title": "无情交易机器",
      "desc": "画像类型"
    },
    "horizontal_content_list": [
      {
        "keyname": "微信号",
        "value": "test_user"
      },
      {
        "keyname": "风险耐受",
        "value": "85"
      }
    ],
    "jump_list": [
      {
        "type": 1,
        "url": "https://your-report-url.com",
        "title": "查看详细报告"
      }
    ]
  }
}
```

---

## ⚠️ 注意事项

### 1. 安全性

官方特别强调：
> **一定要保护好消息推送的 webhook 地址，避免泄漏！**

建议：
- ✓ 使用环境变量存储 webhook URL
- ✓ 不要提交到 git 仓库
- ✓ 定期轮换 webhook（重新创建机器人）
- ✓ 监控异常发送行为

### 2. 频率控制

当前实现每次测评发送一条消息，正常情况下不会超限。

如果未来有批量通知需求，建议：
- 实现消息队列
- 添加限流机制
- 合并多条通知

### 3. 错误处理

当前实现已包含错误处理：
```typescript
if (result.errcode !== 0) {
  throw new Error(`企业微信发送失败: ${result.errmsg} (errcode: ${result.errcode})`);
}
```

常见错误码：
- `0` - 成功
- `45009` - 超过频率限制
- `93000` - 参数错误
- `93004` - 文件类型错误

---

## 📚 参考资料

- [企业微信群机器人官方文档](https://developer.work.weixin.qq.com/document/path/91770)
- [错误码说明](https://developer.work.weixin.qq.com/document/path/90313)
- [Trader DNA 配置指南](./WECOM_WEBHOOK_GUIDE.md)
- [后端测试指南](./BACKEND_TEST.md)

---

## 🎯 总结

**当前实现**：
- ✓ 使用 markdown 格式，稳定可靠
- ✓ 支持字体颜色和紧急预警
- ✓ 兼容所有客户端版本
- ✓ 符合官方最新文档规范

**无需立即升级**，当前实现已经满足需求。如果未来需要更丰富的格式或交互功能，可以参考本文档的升级建议。
