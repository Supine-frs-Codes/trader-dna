/**
 * Property-Based Tests for Data Persistence Round-Trip
 * Feature: trader-dna-deployment, Property 1: 数据持久化 Round-Trip
 * Validates: Requirements 2.3
 *
 * For any valid assessment data (containing wechat, scores, persona),
 * submitting it and reading back the database record should preserve
 * all field values.
 */

import { describe, it, expect } from 'vitest';
import * as fc from 'fast-check';

// --- Inline types and logic matching the Edge Function ---

interface Scores {
  R: number;
  E: number;
  L: number;
  F: number;
  A?: number;
}

interface SubmitRequest {
  wechat: string;
  scores: Scores;
  persona: string;
  radarImage?: string;
  profileAnswers?: Record<string, unknown>;
}

interface DbRecord {
  report_id: string;
  wechat: string;
  scores_r: number;
  scores_e: number;
  scores_l: number;
  scores_f: number;
  scores_a: number;
  persona: string;
  radar_image: string | null;
  profile_answers: Record<string, unknown> | null;
}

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

function generateReportId(): string {
  const timestamp = Date.now();
  const randomPart = Math.random().toString(36).substring(2, 8).toUpperCase();
  return `RPT-${timestamp}-${randomPart}`;
}

/** Simulate the Edge Function's insert payload construction */
function buildDbRecord(data: SubmitRequest): DbRecord {
  const reportId = generateReportId();
  const norm = normalizeScores(data.scores);
  return {
    report_id: reportId,
    wechat: data.wechat.trim(),
    scores_r: norm.R,
    scores_e: norm.E,
    scores_l: norm.L,
    scores_f: norm.F,
    scores_a: norm.A,
    persona: data.persona,
    radar_image: data.radarImage || null,
    profile_answers: data.profileAnswers || null,
  };
}

/** Simulate reading back from DB and mapping to the original shape */
function readBackFromRecord(record: DbRecord): { wechat: string; scores: { R: number; E: number; L: number; F: number; A: number }; persona: string } {
  return {
    wechat: record.wechat,
    scores: {
      R: record.scores_r,
      E: record.scores_e,
      L: record.scores_l,
      F: record.scores_f,
      A: record.scores_a,
    },
    persona: record.persona,
  };
}

// --- Arbitraries ---

const validScoresArb = fc.record({
  R: fc.integer({ min: 0, max: 100 }),
  E: fc.integer({ min: 0, max: 100 }),
  L: fc.integer({ min: 0, max: 100 }),
  F: fc.integer({ min: 0, max: 100 }),
  A: fc.integer({ min: 0, max: 100 }),
});

const validWechatArb = fc.stringOf(
  fc.constantFrom(...'abcdefghijklmnopqrstuvwxyz0123456789_'),
  { minLength: 6, maxLength: 20 }
);

const validPersonaArb = fc.constantFrom(
  '无情交易机器',
  '交易理论大师',
  '多巴胺枪手',
  '无效努力老黄牛',
  '交易小白·潜力股'
);

const validAssessmentArb = fc.record({
  wechat: validWechatArb,
  scores: validScoresArb,
  persona: validPersonaArb,
});

// --- Tests ---

describe('Data Persistence Round-Trip Property Tests', () => {
  /**
   * Property 1: 数据持久化 Round-Trip
   * Feature: trader-dna-deployment, Property 1: 数据持久化 Round-Trip
   * Validates: Requirements 2.3
   *
   * For any valid assessment data, building the DB record and reading it back
   * should yield the same wechat, scores, and persona values.
   */
  it('should preserve all field values through the write/read round-trip', () => {
    fc.assert(
      fc.property(validAssessmentArb, (assessment) => {
        const record = buildDbRecord(assessment);
        const readBack = readBackFromRecord(record);

        // wechat should be preserved (trimmed)
        expect(readBack.wechat).toBe(assessment.wechat.trim());

        // scores should be preserved (already integers in 0-100 range)
        expect(readBack.scores.R).toBe(assessment.scores.R);
        expect(readBack.scores.E).toBe(assessment.scores.E);
        expect(readBack.scores.L).toBe(assessment.scores.L);
        expect(readBack.scores.F).toBe(assessment.scores.F);
        expect(readBack.scores.A).toBe(assessment.scores.A);

        // persona should be preserved
        expect(readBack.persona).toBe(assessment.persona);
      }),
      { numRuns: 100 }
    );
  });

  /**
   * Property: DB record always has a valid report_id
   */
  it('should generate a valid report_id for every record', () => {
    fc.assert(
      fc.property(validAssessmentArb, (assessment) => {
        const record = buildDbRecord(assessment);
        expect(record.report_id).toMatch(/^RPT-\d+-[A-Z0-9]{6}$/);
      }),
      { numRuns: 100 }
    );
  });
});
