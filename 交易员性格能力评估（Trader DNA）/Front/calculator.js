// calculator.js
// Simple persona determination based on scores (R, E, L, F)
// Returns the persona key matching PERSONA_DATA in result.html
/**
 * 德湃双轨制计算引擎
 * @param {Object} profile - 前置5道题的选项 (Q1-Q5)
 * @param {Object} scores - 后置20道题计算出的 R, E, L, F 归一化得分
 */
export function generateFullReport(profile, scores) {
  const { R, E, L, F } = scores;
  const { capital, profitStatus, orderFlowLevel } = profile;

  let persona = "";
  let businessAction = "";

  // 1. 深度系统测评画像判定
  if (E >= 80 && R >= 70) {
    persona = "无情交易机器";
    businessAction = capital === 'A' ? "强推考试盘，放大本金优势" : "推高阶实战营，优化Alpha收益";
  } else if (L >= 80 && E < 30) {
    persona = "交易理论大师";
    businessAction = "推知行合一课程，侧重强制风控工具演示";
  } else if (E < 0 || R < 30) {
    persona = "多巴胺抢手";
    businessAction = "危机公关，强行止损，推风控管理专项营";
  } else {
    persona = "潜力学徒";
    businessAction = "推P1基础培训，建立品牌粘性";
  }

  // 2. 商业价值分层 (针对助手的建议)
  const isHighValue = (capital === 'C' || capital === 'D') && profitStatus === 'C';
  const urgentTag = isHighValue ? "【重点跟进：高净值且急需系统修复】" : "常规维护";

  return {
    persona,
    scores: { R, E, L, F },
    businessAction,
    crmTags: [urgentTag, `品种:${profile.variety}`, `系统:${profile.systemState}`],
    advice: getAdviceByPersona(persona)
  };
}

function getAdviceByPersona(key) {
  const data = {
    "无情交易机器": "您的执行力已达标，目前的瓶颈是视野，建议切入L2流动性挖掘。",
    "交易理论大师": "认知不代表利润，执行力才是提现密码，建议参加魔鬼执行周。",
    "多巴胺抢手": "系统预警！您在用赌博代替交易，请立即停止实盘。"
  };
  return data[key] || "建议从德湃基础体系开始，建立正确的 R-E-L-F 逻辑。";
}
}
