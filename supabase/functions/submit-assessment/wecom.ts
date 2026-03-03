/**
 * 企业微信通知服务
 * Requirements: 4.1, 4.2, 4.3
 * 支持 Markdown 消息和文件消息
 */

// 企业微信消息接口
export interface WeComMessage {
  msgtype: "markdown" | "file";
  markdown?: {
    content: string;
  };
  file?: {
    media_id: string;
  };
}

// 通知数据接口
export interface NotificationData {
  wechat: string;
  persona: string;
  scores: { R: number; E: number; L: number; F: number; A: number };
  corePain: string;
  salesTactics: string[];
  reportId: string;
}

/**
 * 构建企业微信 Markdown 消息
 * Requirements: 4.2, 4.3
 *
 * 消息包含：微信号、画像类型、核心痛点、首攻话术建议、五维得分
 * 当画像类型为"多巴胺枪手"时，添加紧急预警标识
 */
export function buildWeComMessage(data: NotificationData): WeComMessage {
  const { wechat, persona, scores, corePain, salesTactics, reportId } = data;

  const isUrgent = persona === "多巴胺枪手";

  const header = isUrgent
    ? `⚠️ **紧急预警 - 新测评完成**`
    : `📊 **新测评完成通知**`;

  const urgentBanner = isUrgent
    ? `\n> <font color="warning">⚠️ 爆仓高危画像，请立即跟进！</font>\n`
    : "";

  const firstTactic = salesTactics.length > 0 ? salesTactics[0] : "暂无";

  const content = [
    header,
    urgentBanner,
    `**微信号**: ${wechat}`,
    `**画像类型**: ${persona}`,
    `**核心痛点**: ${corePain}`,
    `**报告ID**: ${reportId}`,
    ``,
    `**五维得分**:`,
    `> R(风险耐受): ${scores.R} | E(执行力): ${scores.E} | L(逻辑深度): ${scores.L}`,
    `> F(专注力): ${scores.F} | A(心态韧性): ${scores.A}`,
    ``,
    `**首攻话术建议**:`,
    `> ${firstTactic}`,
  ]
    .filter((line) => line !== undefined)
    .join("\n");

  return {
    msgtype: "markdown",
    markdown: { content },
  };
}

/**
 * 发送企业微信通知
 * Requirements: 4.1
 */
export async function sendNotification(
  webhookUrl: string,
  message: WeComMessage
): Promise<boolean> {
  const response = await fetch(webhookUrl, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(message),
  });

  if (!response.ok) {
    throw new Error(`企业微信 API 返回 ${response.status}`);
  }

  const result = await response.json();

  if (result.errcode !== 0) {
    throw new Error(`企业微信发送失败: ${result.errmsg} (errcode: ${result.errcode})`);
  }

  return true;
}

/**
 * 上传文件到企业微信并获取 media_id
 * 注意：企业微信群机器人 Webhook 不支持直接上传文件
 * 需要使用企业微信应用 API
 */
export async function uploadFileToWeCom(
  fileUrl: string,
  fileName: string
): Promise<string | null> {
  // 企业微信应用配置
  const corpId = Deno.env.get("WECOM_CORP_ID");
  const corpSecret = Deno.env.get("WECOM_CORP_SECRET");

  if (!corpId || !corpSecret) {
    console.warn("企业微信应用配置缺失，无法上传文件");
    return null;
  }

  try {
    // 1. 获取 access_token
    const tokenResponse = await fetch(
      `https://qyapi.weixin.qq.com/cgi-bin/gettoken?corpid=${corpId}&corpsecret=${corpSecret}`
    );
    const tokenData = await tokenResponse.json();

    if (tokenData.errcode !== 0) {
      throw new Error(`获取 access_token 失败: ${tokenData.errmsg}`);
    }

    const accessToken = tokenData.access_token;

    // 2. 下载 PDF 文件
    const fileResponse = await fetch(fileUrl);
    const fileBlob = await fileResponse.blob();

    // 3. 上传到企业微信
    const formData = new FormData();
    formData.append("media", fileBlob, fileName);

    const uploadResponse = await fetch(
      `https://qyapi.weixin.qq.com/cgi-bin/media/upload?access_token=${accessToken}&type=file`,
      {
        method: "POST",
        body: formData,
      }
    );

    const uploadData = await uploadResponse.json();

    if (uploadData.errcode !== 0) {
      throw new Error(`文件上传失败: ${uploadData.errmsg}`);
    }

    return uploadData.media_id;
  } catch (error) {
    console.error("企业微信文件上传失败:", error);
    return null;
  }
}

/**
 * 发送带 PDF 链接的 Markdown 消息
 */
export function buildWeComMessageWithPDF(
  data: NotificationData,
  pdfUrl: string
): WeComMessage {
  const { wechat, persona, scores, corePain, salesTactics, reportId } = data;

  const isUrgent = persona === "多巴胺枪手";

  const header = isUrgent
    ? `⚠️ **紧急预警 - 新测评完成**`
    : `📊 **新测评完成通知**`;

  const urgentBanner = isUrgent
    ? `\n> <font color="warning">⚠️ 爆仓高危画像，请立即跟进！</font>\n`
    : "";

  const firstTactic = salesTactics.length > 0 ? salesTactics[0] : "暂无";

  const content = [
    header,
    urgentBanner,
    `**微信号**: ${wechat}`,
    `**画像类型**: ${persona}`,
    `**核心痛点**: ${corePain}`,
    `**报告ID**: ${reportId}`,
    ``,
    `**五维得分**:`,
    `> R(风险耐受): ${scores.R} | E(执行力): ${scores.E} | L(逻辑深度): ${scores.L}`,
    `> F(专注力): ${scores.F} | A(心态韧性): ${scores.A}`,
    ``,
    `**首攻话术建议**:`,
    `> ${firstTactic}`,
    ``,
    `📄 **[点击下载完整 PDF 报告](${pdfUrl})**`,
  ]
    .filter((line) => line !== undefined)
    .join("\n");

  return {
    msgtype: "markdown",
    markdown: { content },
  };
}

/**
 * 发送测评完成通知到企业微信（完整流程）
 * Requirements: 4.1, 4.4
 * 
 * @param pdfUrl 可选的 PDF 报告 URL
 */
export async function notifyWeCom(
  data: NotificationData,
  pdfUrl?: string
): Promise<boolean> {
  const webhookUrl = Deno.env.get("WECOM_WEBHOOK_URL");

  if (!webhookUrl) {
    console.warn("企业微信 Webhook URL 未配置，跳过通知");
    return false;
  }

  try {
    // 如果有 PDF URL，发送带链接的消息
    const message = pdfUrl
      ? buildWeComMessageWithPDF(data, pdfUrl)
      : buildWeComMessage(data);
    
    return await sendNotification(webhookUrl, message);
  } catch (error) {
    console.error("企业微信通知失败:", error instanceof Error ? error.message : error);
    return false;
  }
}
