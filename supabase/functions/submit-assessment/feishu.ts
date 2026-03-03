/**
 * 飞书多维表格集成服务
 * Requirements: 3.1, 3.3, 3.4
 */

// 飞书 API 基础 URL
const FEISHU_API_BASE = "https://open.feishu.cn/open-apis";

// 多维表格记录接口
export interface BitableRecord {
  fields: {
    微信号: string;
    画像类型: string;
    风险分数: number;
    执行分数: number;
    逻辑分数: number;
    专注分数: number;
    心态分数: number;
    核心痛点: string;
    测评时间: number; // Unix 时间戳 (毫秒)
    报告ID: string;
  };
}

// 飞书 tenant_access_token 响应
interface TokenResponse {
  code: number;
  msg: string;
  tenant_access_token: string;
  expire: number;
}

// 飞书 API 通用响应
interface FeishuApiResponse {
  code: number;
  msg: string;
  data?: unknown;
}

/**
 * 获取飞书 tenant_access_token
 * Requirements: 3.4
 */
export async function getAccessToken(appId: string, appSecret: string): Promise<string> {
  const response = await fetch(`${FEISHU_API_BASE}/auth/v3/tenant_access_token/internal`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      app_id: appId,
      app_secret: appSecret,
    }),
  });

  if (!response.ok) {
    throw new Error(`飞书认证请求失败: HTTP ${response.status}`);
  }

  const result: TokenResponse = await response.json();

  if (result.code !== 0) {
    throw new Error(`飞书认证失败: ${result.msg} (code: ${result.code})`);
  }

  return result.tenant_access_token;
}

/**
 * 添加记录到飞书多维表格
 * Requirements: 3.1, 3.4
 */
export async function addBitableRecord(
  accessToken: string,
  appToken: string,
  tableId: string,
  record: BitableRecord
): Promise<boolean> {
  const url = `${FEISHU_API_BASE}/bitable/v1/apps/${appToken}/tables/${tableId}/records`;

  const response = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${accessToken}`,
    },
    body: JSON.stringify(record),
  });

  if (!response.ok) {
    throw new Error(`飞书多维表格写入失败: HTTP ${response.status}`);
  }

  const result: FeishuApiResponse = await response.json();

  if (result.code !== 0) {
    throw new Error(`飞书多维表格写入失败: ${result.msg} (code: ${result.code})`);
  }

  return true;
}

/**
 * 辅助函数：延迟
 */
function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/**
 * 同步测评数据到飞书多维表格（带重试机制）
 * Requirements: 3.1, 3.3
 */
export async function syncToFeishu(data: {
  wechat: string;
  persona: string;
  scores: { R: number; E: number; L: number; F: number; A: number };
  corePain: string;
  reportId: string;
}): Promise<boolean> {
  const appId = Deno.env.get("FEISHU_APP_ID");
  const appSecret = Deno.env.get("FEISHU_APP_SECRET");
  const bitableId = Deno.env.get("FEISHU_BITABLE_ID");
  const tableId = Deno.env.get("FEISHU_TABLE_ID") || "";

  if (!appId || !appSecret || !bitableId) {
    console.warn("飞书环境变量未配置，跳过同步");
    return false;
  }

  const maxRetries = 3;
  let lastError: Error | null = null;

  for (let attempt = 0; attempt < maxRetries; attempt++) {
    try {
      const accessToken = await getAccessToken(appId, appSecret);

      const record: BitableRecord = {
        fields: {
          微信号: data.wechat,
          画像类型: data.persona,
          风险分数: data.scores.R,
          执行分数: data.scores.E,
          逻辑分数: data.scores.L,
          专注分数: data.scores.F,
          心态分数: data.scores.A,
          核心痛点: data.corePain,
          测评时间: Date.now(),
          报告ID: data.reportId,
        },
      };

      await addBitableRecord(accessToken, bitableId, tableId, record);
      return true;
    } catch (error) {
      lastError = error instanceof Error ? error : new Error(String(error));
      console.error(`飞书同步第 ${attempt + 1} 次尝试失败:`, lastError.message);

      if (attempt < maxRetries - 1) {
        await sleep(1000 * (attempt + 1)); // 指数退避
      }
    }
  }

  console.error("飞书同步在重试后仍然失败:", lastError?.message);
  return false;
}
