/**
 * submit-assessment Edge Function
 * 接收测评数据、验证、存储、触发第三方集成
 * Requirements: 5.1, 5.2, 5.4, 5.5
 */

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { calculatePersona, generateReportId, PERSONA_DATA, type Scores } from "./persona.ts";
import { syncToFeishu } from "./feishu.ts";
import { notifyWeCom } from "./wecom.ts";
import { generateAndUploadPDF, type PDFReportData } from "./pdf.ts";

// CORS 头配置
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// 请求体接口
interface SubmitRequest {
  name?: string;
  wechat: string;
  scores: Scores;
  persona?: string;
  radarImage?: string;
  profileAnswers?: Record<string, unknown>;
}

// 响应体接口
interface SubmitResponse {
  success: boolean;
  reportId: string;
  message: string;
  errors?: string[];
}

// 验证错误接口
interface ValidationResult {
  valid: boolean;
  errors: string[];
}

/**
 * 验证请求数据完整性
 * Requirements: 5.2
 */
export function validateRequest(data: unknown): ValidationResult {
  const errors: string[] = [];

  if (!data || typeof data !== "object") {
    return { valid: false, errors: ["请求数据无效"] };
  }

  const request = data as Partial<SubmitRequest>;

  // 验证 wechat 必填
  if (!request.wechat || typeof request.wechat !== "string" || request.wechat.trim() === "") {
    errors.push("缺少必填字段: wechat");
  }

  // 验证 scores 必填
  if (!request.scores || typeof request.scores !== "object") {
    errors.push("缺少必填字段: scores");
  } else {
    const scores = request.scores;
    const requiredScoreFields = ["R", "E", "L", "F"] as const;
    
    for (const field of requiredScoreFields) {
      if (typeof scores[field] !== "number") {
        errors.push(`scores.${field} 必须是数字`);
      }
    }
  }

  // 验证 persona 必填
  if (!request.persona || typeof request.persona !== "string" || request.persona.trim() === "") {
    errors.push("缺少必填字段: persona");
  }

  return {
    valid: errors.length === 0,
    errors,
  };
}

/**
 * 规范化分数值（确保在有效范围内）
 */
function normalizeScores(scores: Scores): { R: number; E: number; L: number; F: number; A: number } {
  const clamp = (value: number, min: number, max: number) => Math.max(min, Math.min(max, value));
  
  return {
    R: clamp(Math.round(scores.R || 0), 0, 100),
    E: clamp(Math.round(scores.E || 0), 0, 100),
    L: clamp(Math.round(scores.L || 0), 0, 100),
    F: clamp(Math.round(scores.F || 0), 0, 100),
    A: clamp(Math.round(scores.A ?? Math.round((scores.R + scores.E) / 2)), 0, 100),
  };
}

serve(async (req: Request): Promise<Response> => {
  // 处理 CORS 预检请求
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  // 只接受 POST 请求
  if (req.method !== "POST") {
    return new Response(
      JSON.stringify({ success: false, reportId: "", message: "只支持 POST 请求" }),
      { status: 405, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }

  try {
    // 解析请求体
    let requestData: unknown;
    try {
      requestData = await req.json();
    } catch {
      return new Response(
        JSON.stringify({ success: false, reportId: "", message: "无效的 JSON 格式" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 验证请求数据 (Requirements: 5.2)
    const validation = validateRequest(requestData);
    if (!validation.valid) {
      return new Response(
        JSON.stringify({
          success: false,
          reportId: "",
          message: "数据验证失败",
          errors: validation.errors,
        } as SubmitResponse),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const data = requestData as SubmitRequest;

    // 生成报告 ID
    const reportId = generateReportId();

    // 规范化分数
    const normalizedScores = normalizeScores(data.scores);

    // 计算画像类型（如果未提供或需要验证）
    const calculatedPersona = calculatePersona(data.scores);
    const persona = data.persona || calculatedPersona;

    // 创建 Supabase 客户端
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!supabaseUrl || !supabaseServiceKey) {
      console.error("Missing Supabase environment variables");
      return new Response(
        JSON.stringify({
          success: false,
          reportId: "",
          message: "服务器配置错误",
        } as SubmitResponse),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // 写入数据库 (Requirements: 5.4)
    const { error: dbError } = await supabase.from("assessments").insert({
      report_id: reportId,
      wechat: data.wechat.trim(),
      scores_r: normalizedScores.R,
      scores_e: normalizedScores.E,
      scores_l: normalizedScores.L,
      scores_f: normalizedScores.F,
      scores_a: normalizedScores.A,
      persona: persona,
      radar_image: data.radarImage || null,
      profile_answers: data.profileAnswers || null,
      feishu_synced: false,
      wecom_notified: false,
      pdf_generated: false,
      pdf_url: null,
    });

    if (dbError) {
      console.error("Database insert error:", dbError);
      return new Response(
        JSON.stringify({
          success: false,
          reportId: "",
          message: "数据保存失败，请稍后重试",
          errors: [dbError.message],
        } as SubmitResponse),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 第三方集成：飞书多维表格同步 (Requirements: 3.1, 3.2)
    const errors: string[] = [];

    const personaConfig = PERSONA_DATA[persona as keyof typeof PERSONA_DATA];
    const corePain = personaConfig?.corePain || "";

    try {
      const feishuSynced = await syncToFeishu({
        wechat: data.wechat.trim(),
        persona,
        scores: normalizedScores,
        corePain,
        reportId,
      });

      if (feishuSynced) {
        await supabase
          .from("assessments")
          .update({ feishu_synced: true })
          .eq("report_id", reportId);
      } else {
        errors.push("飞书同步失败");
      }
    } catch (feishuError) {
      console.error("Feishu sync error:", feishuError);
      errors.push("飞书同步异常");
    }

    // PDF 报告生成（异步，不阻塞响应）
    let pdfUrl: string | null = null;
    try {
      const pdfData: PDFReportData = {
        reportId,
        name: data.name || "用户",
        wechat: data.wechat.trim(),
        persona,
        scores: normalizedScores,
        corePain,
        salesTactics: personaConfig?.salesTactics || [],
        timestamp: new Date().toISOString(),
      };

      pdfUrl = await generateAndUploadPDF(pdfData);

      if (pdfUrl) {
        await supabase
          .from("assessments")
          .update({ pdf_generated: true, pdf_url: pdfUrl })
          .eq("report_id", reportId);
        
        console.log("✅ PDF 报告已生成:", pdfUrl);
      } else {
        errors.push("PDF 生成失败");
      }
    } catch (pdfError) {
      console.error("PDF generation error:", pdfError);
      errors.push("PDF 生成异常");
    }

    // 第三方集成：企业微信通知 (Requirements: 4.1, 4.4)
    // 如果 PDF 生成成功，在通知中包含下载链接
    try {
      console.log(`准备发送企业微信通知...`);
      console.log(`  PDF URL: ${pdfUrl || '(未生成)'}`);
      
      const wecomNotified = await notifyWeCom(
        {
          wechat: data.wechat.trim(),
          persona,
          scores: normalizedScores,
          corePain,
          salesTactics: personaConfig?.salesTactics || [],
          reportId,
        },
        pdfUrl || undefined
      );

      if (wecomNotified) {
        console.log(`✅ 企业微信通知发送成功`);
        await supabase
          .from("assessments")
          .update({ wecom_notified: true })
          .eq("report_id", reportId);
      } else {
        console.error(`❌ 企业微信通知发送失败`);
        errors.push("企业微信通知失败");
      }
    } catch (wecomError) {
      console.error("WeCom notification error:", wecomError);
      errors.push("企业微信通知异常");
    }

    // 返回成功响应 (Requirements: 5.5)
    const response: SubmitResponse = {
      success: true,
      reportId: reportId,
      message: "测评数据已提交成功",
      ...(errors.length > 0 ? { errors } : {}),
    };

    return new Response(JSON.stringify(response), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });

  } catch (error) {
    console.error("Unexpected error:", error);
    return new Response(
      JSON.stringify({
        success: false,
        reportId: "",
        message: "服务器内部错误",
        errors: [error instanceof Error ? error.message : "未知错误"],
      } as SubmitResponse),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
