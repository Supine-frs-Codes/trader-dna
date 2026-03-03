/**
 * PDF 报告生成服务
 * 使用 HTML 模板 + 外部 API 生成真正的 PDF 文件
 */

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

export interface PDFReportData {
  reportId: string;
  name: string;
  wechat: string;
  persona: string;
  scores: { R: number; E: number; L: number; F: number; A: number };
  corePain: string;
  salesTactics: string[];
  timestamp: string;
}

/**
 * 生成 HTML 报告模板
 */
function generateHTMLReport(data: PDFReportData): string {
  const { reportId, name, wechat, persona, scores, corePain, timestamp } = data;
  
  const date = new Date(timestamp).toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  });

  return `
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>交易员 DNA 评估报告</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: 'Microsoft YaHei', 'SimHei', Arial, sans-serif;
      line-height: 1.6;
      color: #333;
      background: #fff;
      padding: 40px;
    }
    .header {
      text-align: center;
      margin-bottom: 40px;
      border-bottom: 3px solid #ef4444;
      padding-bottom: 20px;
    }
    .header h1 {
      color: #ef4444;
      font-size: 32px;
      margin-bottom: 10px;
    }
    .header h2 {
      color: #666;
      font-size: 20px;
      font-weight: normal;
    }
    .section {
      margin-bottom: 30px;
    }
    .section-title {
      color: #ef4444;
      font-size: 20px;
      font-weight: bold;
      margin-bottom: 15px;
      padding-bottom: 8px;
      border-bottom: 2px solid #fecaca;
    }
    .info-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 10px;
      margin-bottom: 20px;
    }
    .info-item {
      padding: 10px;
      background: #f9fafb;
      border-radius: 4px;
    }
    .info-label {
      color: #666;
      font-size: 14px;
      margin-bottom: 4px;
    }
    .info-value {
      color: #111;
      font-size: 16px;
      font-weight: bold;
    }
    .persona-box {
      background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%);
      padding: 20px;
      border-radius: 8px;
      text-align: center;
      margin-bottom: 20px;
    }
    .persona-type {
      font-size: 28px;
      font-weight: bold;
      color: #92400e;
    }
    .scores-grid {
      display: grid;
      grid-template-columns: repeat(5, 1fr);
      gap: 15px;
      margin-bottom: 20px;
    }
    .score-card {
      background: #f3f4f6;
      padding: 15px;
      border-radius: 8px;
      text-align: center;
    }
    .score-label {
      color: #666;
      font-size: 12px;
      margin-bottom: 8px;
    }
    .score-value {
      color: #ef4444;
      font-size: 32px;
      font-weight: bold;
    }
    .score-name {
      color: #999;
      font-size: 10px;
      margin-top: 4px;
    }
    .pain-box {
      background: #fef2f2;
      border-left: 4px solid #ef4444;
      padding: 20px;
      border-radius: 4px;
      margin-bottom: 20px;
    }
    .pain-text {
      color: #991b1b;
      font-size: 16px;
      line-height: 1.8;
    }
    .suggestions {
      background: #f0fdf4;
      border-left: 4px solid #10b981;
      padding: 20px;
      border-radius: 4px;
    }
    .suggestion-item {
      margin-bottom: 15px;
      padding-left: 20px;
      position: relative;
    }
    .suggestion-item:before {
      content: "✓";
      position: absolute;
      left: 0;
      color: #10b981;
      font-weight: bold;
    }
    .footer {
      margin-top: 40px;
      padding-top: 20px;
      border-top: 2px solid #e5e7eb;
      text-align: center;
      color: #999;
      font-size: 12px;
    }
  </style>
</head>
<body>
  <div class="header">
    <h1>德湃交易 Deltapex Trading</h1>
    <h2>交易员 DNA 评估报告</h2>
  </div>

  <div class="section">
    <div class="section-title">基本信息</div>
    <div class="info-grid">
      <div class="info-item">
        <div class="info-label">姓名</div>
        <div class="info-value">${name}</div>
      </div>
      <div class="info-item">
        <div class="info-label">微信号</div>
        <div class="info-value">${wechat}</div>
      </div>
      <div class="info-item">
        <div class="info-label">报告编号</div>
        <div class="info-value">${reportId}</div>
      </div>
      <div class="info-item">
        <div class="info-label">生成时间</div>
        <div class="info-value">${date}</div>
      </div>
    </div>
  </div>

  <div class="section">
    <div class="section-title">画像类型</div>
    <div class="persona-box">
      <div class="persona-type">${persona}</div>
    </div>
  </div>

  <div class="section">
    <div class="section-title">五维能力评估</div>
    <div class="scores-grid">
      <div class="score-card">
        <div class="score-label">风险耐受度</div>
        <div class="score-value">${scores.R}</div>
        <div class="score-name">Risk</div>
      </div>
      <div class="score-card">
        <div class="score-label">执行力</div>
        <div class="score-value">${scores.E}</div>
        <div class="score-name">Execution</div>
      </div>
      <div class="score-card">
        <div class="score-label">逻辑深度</div>
        <div class="score-value">${scores.L}</div>
        <div class="score-name">Logic</div>
      </div>
      <div class="score-card">
        <div class="score-label">专注力</div>
        <div class="score-value">${scores.F}</div>
        <div class="score-name">Focus</div>
      </div>
      <div class="score-card">
        <div class="score-label">心态韧性</div>
        <div class="score-value">${scores.A}</div>
        <div class="score-name">Attitude</div>
      </div>
    </div>
  </div>

  <div class="section">
    <div class="section-title">核心痛点分析</div>
    <div class="pain-box">
      <div class="pain-text">${corePain}</div>
    </div>
  </div>

  <div class="section">
    <div class="section-title">系统优化建议</div>
    <div class="suggestions">
      <div class="suggestion-item">
        <strong>认知重塑：</strong>建立正确的订单流思维框架，理解市场微观结构
      </div>
      <div class="suggestion-item">
        <strong>行为固化：</strong>通过模拟盘训练，将策略转化为肌肉记忆
      </div>
      <div class="suggestion-item">
        <strong>系统闭环：</strong>建立完整的交易系统，实现稳定盈利
      </div>
    </div>
  </div>

  <div class="footer">
    <p>© 2026 Deltapex Trading. All rights reserved.</p>
    <p>本报告仅供参考，不构成投资建议</p>
    <p>添加德湃助理 Sera，获取针对您画像的专属优化方案</p>
  </div>
</body>
</html>
  `.trim();
}

/**
 * 使用 PDF API 生成真实 PDF
 * 支持多个 PDF 服务商，优先使用 PDFShift
 */
async function generatePDFFromHTML(html: string): Promise<Uint8Array | null> {
  try {
    const apiKey = Deno.env.get("PDF_API_KEY");
    
    if (apiKey) {
      console.log("========================================");
      console.log("使用 PDF API 生成真实 PDF...");
      console.log(`API Key 长度: ${apiKey.length} 字符`);
      
      // 方案 1: PDFShift API（推荐）
      // 官网: https://pdfshift.io/
      // 免费额度: 50 次/月
      // 认证方式: X-API-Key header
      try {
        console.log("发送请求到 PDFShift API...");
        console.log(`HTML 长度: ${html.length} 字符`);
        
        const response = await fetch("https://api.pdfshift.io/v3/convert/pdf", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "X-API-Key": apiKey,
          },
          body: JSON.stringify({
            source: html,
            format: "A4",
            margin: "20mm",
          }),
        });

        console.log(`PDFShift API 响应状态: ${response.status}`);

        if (response.ok) {
          const pdfBuffer = await response.arrayBuffer();
          console.log(`✓ PDFShift API 生成成功，PDF 大小: ${pdfBuffer.byteLength} bytes`);
          console.log("========================================");
          return new Uint8Array(pdfBuffer);
        } else {
          const errorText = await response.text();
          console.error("❌ PDFShift API 失败:");
          console.error(`   状态码: ${response.status}`);
          console.error(`   错误信息: ${errorText}`);
          console.error("========================================");
        }
      } catch (error) {
        console.error("❌ PDFShift API 调用异常:", error);
        console.error("   错误详情:", error instanceof Error ? error.message : String(error));
        console.error("========================================");
      }
      
      // 如果 PDFShift 失败，可以在这里添加其他服务作为备用
      // 例如: API2PDF, PDFLayer 等
    } else {
      console.log("未配置 PDF_API_KEY，将使用备用文本 PDF");
    }
  } catch (error) {
    console.error("PDF API 调用异常:", error);
  }

  console.log("使用备用文本 PDF 方案...");
  return null;
}

/**
 * 生成 PDF 内容（主函数）
 */
async function generatePDFContent(data: PDFReportData): Promise<Uint8Array> {
  // 1. 生成 HTML 报告
  const html = generateHTMLReport(data);
  
  // 2. 尝试使用 HTML2PDF API
  const pdfFromHTML = await generatePDFFromHTML(html);
  if (pdfFromHTML) {
    return pdfFromHTML;
  }

  // 3. 备用方案：生成文本格式 PDF
  return generateTextPDF(data);
}

/**
 * 生成文本格式的 PDF（备用方案）
 */
function generateTextPDF(data: PDFReportData): Uint8Array {
  const { reportId, name, wechat, persona, scores, corePain, timestamp } = data;
  
  const date = new Date(timestamp).toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  });

  const textReport = `
========================================
德湃交易 Deltapex Trading
交易员 DNA 评估报告
========================================

基本信息
----------------------------------------
姓名: ${name}
微信号: ${wechat}
报告编号: ${reportId}
生成时间: ${date}

画像类型
----------------------------------------
${persona}

五维能力评估
----------------------------------------
风险耐受度 (R): ${scores.R}
执行力 (E): ${scores.E}
逻辑深度 (L): ${scores.L}
专注力 (F): ${scores.F}
心态韧性 (A): ${scores.A}

核心痛点分析
----------------------------------------
${corePain}

系统优化建议
----------------------------------------
1. 认知重塑：建立正确的订单流思维框架
2. 行为固化：通过模拟盘训练，将策略转化为肌肉记忆
3. 系统闭环：建立完整的交易系统，实现稳定盈利

添加德湃助理 Sera，获取针对您画像的专属优化方案。

========================================
© 2026 Deltapex Trading. All rights reserved.
本报告仅供参考，不构成投资建议
========================================
`.trim();

  return new TextEncoder().encode(textReport);
}

/**
 * 上传 PDF 到 Supabase Storage
 */
export async function uploadPDFToStorage(
  pdfData: Uint8Array,
  reportId: string
): Promise<string | null> {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

  if (!supabaseUrl || !supabaseServiceKey) {
    console.error("Supabase 配置缺失");
    return null;
  }

  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  try {
    // 使用 .pdf 扩展名
    const fileName = `reports/${reportId}.pdf`;
    
    console.log(`上传文件: ${fileName}, 大小: ${pdfData.length} bytes`);
    
    const { data, error } = await supabase.storage
      .from("assessment-reports")
      .upload(fileName, pdfData, {
        contentType: "application/pdf",
        upsert: true,
      });

    if (error) {
      console.error("文件上传失败:", error);
      return null;
    }

    console.log("✓ 文件上传成功:", data);

    // 生成签名 URL（有效期 1 年）
    const { data: urlData, error: urlError } = await supabase.storage
      .from("assessment-reports")
      .createSignedUrl(fileName, 31536000); // 1 year

    if (urlError) {
      console.error("签名 URL 生成失败:", urlError);
      
      // 备用方案：生成公开 URL
      console.log("尝试生成公开 URL...");
      const { data: publicUrlData } = supabase.storage
        .from("assessment-reports")
        .getPublicUrl(fileName);
      
      if (publicUrlData?.publicUrl) {
        console.log("✓ 公开 URL 已生成");
        return publicUrlData.publicUrl;
      }
      
      return null;
    }

    if (urlData?.signedUrl) {
      console.log("✓ 签名 URL 已生成");
      console.log(`   URL 长度: ${urlData.signedUrl.length} 字符`);
      return urlData.signedUrl;
    } else {
      console.error("签名 URL 数据为空");
      return null;
    }
  } catch (error) {
    console.error("上传异常:", error);
    return null;
  }
}

/**
 * 生成并上传 PDF 报告（完整流程）
 */
export async function generateAndUploadPDF(
  data: PDFReportData
): Promise<string | null> {
  try {
    console.log(`========================================`);
    console.log(`开始生成 PDF 报告: ${data.reportId}`);
    console.log(`用户: ${data.name} (${data.wechat})`);
    console.log(`画像: ${data.persona}`);
    console.log(`========================================`);
    
    // 1. 生成 PDF 内容
    const pdfData = await generatePDFContent(data);
    console.log(`✓ PDF 已生成，大小: ${pdfData.length} bytes`);

    // 2. 上传到 Storage
    const pdfUrl = await uploadPDFToStorage(pdfData, data.reportId);
    
    if (pdfUrl) {
      console.log(`✅ PDF 报告生成成功!`);
      console.log(`   URL: ${pdfUrl.substring(0, 80)}...`);
    } else {
      console.error(`❌ PDF 上传失败`);
    }

    console.log(`========================================`);
    return pdfUrl;
  } catch (error) {
    console.error("PDF 生成流程失败:", error);
    console.error("错误详情:", error instanceof Error ? error.message : String(error));
    return null;
  }
}
