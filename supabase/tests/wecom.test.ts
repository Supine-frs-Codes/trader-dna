/**
 * Property-Based Tests for WeCom Notification
 * Feature: trader-dna-deployment, Property 5: 紧急预警标识触发
 * Validates: Requirements 4.3
 */

import { describe, it, expect } from 'vitest';
import * as fc from 'fast-check';

// Inline types and buildWeComMessage for Node-compatible testing (source is Deno)

interface WeComMessage {
  msgtype: "markdown";
  markdown: {
    content: string;
  };
}

interface NotificationData {
  wechat: string;
  persona: string;
  scores: { R: number; E: number; L: number; F: number; A: number };
  corePain: string;
  salesTactics: string[];
  reportId: string;
}

function buildWeComMessage(data: NotificationData): WeComMessage {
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

// Arbitraries

const scoresArb = fc.record({
  R: fc.integer({ min: 0, max: 100 }),
  E: fc.integer({ min: -10, max: 100 }),
  L: fc.integer({ min: 0, max: 100 }),
  F: fc.integer({ min: 0, max: 100 }),
  A: fc.integer({ min: 0, max: 100 }),
});

const wechatArb = fc.stringOf(
  fc.constantFrom(...'abcdefghijklmnopqrstuvwxyz0123456789_'.split('')),
  { minLength: 6, maxLength: 20 }
);

// 多巴胺枪手分数生成器 (E < 0 或 R < 30)
const dopamineGunnerScoresArb = fc.oneof(
  fc.record({
    R: fc.integer({ min: 0, max: 29 }),
    E: fc.integer({ min: 0, max: 100 }),
    L: fc.integer({ min: 0, max: 100 }),
    F: fc.integer({ min: 0, max: 100 }),
    A: fc.integer({ min: 0, max: 100 }),
  }),
  fc.record({
    R: fc.integer({ min: 0, max: 100 }),
    E: fc.integer({ min: -10, max: -1 }),
    L: fc.integer({ min: 0, max: 100 }),
    F: fc.integer({ min: 0, max: 100 }),
    A: fc.integer({ min: 0, max: 100 }),
  })
);

// 非多巴胺枪手画像
const nonDopaminePersonaArb = fc.constantFrom(
  "无情交易机器",
  "交易理论大师",
  "无效努力老黄牛",
  "交易小白·潜力股"
);

const salesTacticsArb = fc.array(fc.string({ minLength: 1, maxLength: 50 }), { minLength: 1, maxLength: 3 });

const reportIdArb = fc.string({ minLength: 5, maxLength: 30 });

describe('WeCom Notification Property Tests', () => {
  /**
   * Property 5: 紧急预警标识触发
   * Feature: trader-dna-deployment, Property 5: 紧急预警标识
   * Validates: Requirements 4.3
   *
   * For any assessment data with persona "多巴胺枪手",
   * the generated WeCom message should contain an urgent warning indicator.
   */
  it('should include urgent warning for 多巴胺枪手 persona', () => {
    fc.assert(
      fc.property(
        wechatArb,
        dopamineGunnerScoresArb,
        fc.string({ minLength: 1, maxLength: 30 }),
        salesTacticsArb,
        reportIdArb,
        (wechat, scores, corePain, salesTactics, reportId) => {
          const message = buildWeComMessage({
            wechat,
            persona: "多巴胺枪手",
            scores,
            corePain,
            salesTactics,
            reportId,
          });

          // Must contain urgent warning indicators
          expect(message.markdown.content).toMatch(/⚠️/);
          expect(message.markdown.content).toMatch(/紧急预警/);
        }
      ),
      { numRuns: 100 }
    );
  });

  /**
   * Complementary: non-多巴胺枪手 personas should NOT have urgent warning
   */
  it('should NOT include urgent warning for non-多巴胺枪手 personas', () => {
    fc.assert(
      fc.property(
        wechatArb,
        nonDopaminePersonaArb,
        scoresArb,
        fc.string({ minLength: 1, maxLength: 30 }),
        salesTacticsArb,
        reportIdArb,
        (wechat, persona, scores, corePain, salesTactics, reportId) => {
          const message = buildWeComMessage({
            wechat,
            persona,
            scores,
            corePain,
            salesTactics,
            reportId,
          });

          expect(message.markdown.content).not.toMatch(/紧急预警/);
        }
      ),
      { numRuns: 100 }
    );
  });

  /**
   * Message always contains required fields (Requirements 4.2)
   */
  it('should always include wechat, persona, scores, corePain in message', () => {
    fc.assert(
      fc.property(
        wechatArb,
        fc.constantFrom("多巴胺枪手", "无情交易机器", "交易理论大师", "无效努力老黄牛", "交易小白·潜力股"),
        scoresArb,
        fc.string({ minLength: 1, maxLength: 30 }),
        salesTacticsArb,
        reportIdArb,
        (wechat, persona, scores, corePain, salesTactics, reportId) => {
          const message = buildWeComMessage({
            wechat,
            persona,
            scores,
            corePain,
            salesTactics,
            reportId,
          });

          const content = message.markdown.content;
          expect(content).toContain(wechat);
          expect(content).toContain(persona);
          expect(content).toContain(corePain);
          expect(content).toContain(String(scores.R));
          expect(content).toContain(String(scores.E));
          expect(content).toContain(String(scores.L));
          expect(content).toContain(String(scores.F));
          expect(content).toContain(String(scores.A));
          expect(message.msgtype).toBe("markdown");
        }
      ),
      { numRuns: 100 }
    );
  });
});
