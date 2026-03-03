/**
 * Property-Based Tests for Data Validation
 * Feature: trader-dna-deployment, Property 2: 数据验证 - 必填字段检查
 * Validates: Requirements 5.2
 */

import { describe, it, expect } from 'vitest';
import * as fc from 'fast-check';

// Inline the validation logic for testing (same as in index.ts)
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
  persona?: string;
  radarImage?: string;
  profileAnswers?: Record<string, unknown>;
}

interface ValidationResult {
  valid: boolean;
  errors: string[];
}

/**
 * Validate request data completeness
 * Requirements: 5.2
 */
function validateRequest(data: unknown): ValidationResult {
  const errors: string[] = [];

  if (!data || typeof data !== "object") {
    return { valid: false, errors: ["请求数据无效"] };
  }

  const request = data as Partial<SubmitRequest>;

  // Validate wechat required
  if (!request.wechat || typeof request.wechat !== "string" || request.wechat.trim() === "") {
    errors.push("缺少必填字段: wechat");
  }

  // Validate scores required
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

  // Validate persona required
  if (!request.persona || typeof request.persona !== "string" || request.persona.trim() === "") {
    errors.push("缺少必填字段: persona");
  }

  return {
    valid: errors.length === 0,
    errors,
  };
}

// Arbitraries for test data generation
const validScoresArb = fc.record({
  R: fc.integer({ min: 0, max: 100 }),
  E: fc.integer({ min: -10, max: 100 }),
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

// Invalid data arbitraries
const invalidAssessmentMissingWechatArb = fc.record({
  scores: validScoresArb,
  persona: validPersonaArb,
});

const invalidAssessmentMissingScoresArb = fc.record({
  wechat: validWechatArb,
  persona: validPersonaArb,
});

const invalidAssessmentMissingPersonaArb = fc.record({
  wechat: validWechatArb,
  scores: validScoresArb,
});

describe('Data Validation Property Tests', () => {
  /**
   * Property 2: 数据验证 - 必填字段检查
   * Feature: trader-dna-deployment, Property 2: 数据验证
   * Validates: Requirements 5.2
   * 
   * For any request data missing required fields (wechat, scores, or persona),
   * the Edge Function should return a validation error response (success: false),
   * and no record should be created in the database.
   */
  describe('Valid data should pass validation', () => {
    it('should accept valid assessment data with all required fields', () => {
      fc.assert(
        fc.property(validAssessmentArb, (assessment) => {
          const result = validateRequest(assessment);
          expect(result.valid).toBe(true);
          expect(result.errors).toHaveLength(0);
        }),
        { numRuns: 100 }
      );
    });
  });

  describe('Invalid data should fail validation', () => {
    /**
     * Property: Missing wechat should fail validation
     */
    it('should reject data missing wechat field', () => {
      fc.assert(
        fc.property(invalidAssessmentMissingWechatArb, (data) => {
          const result = validateRequest(data);
          expect(result.valid).toBe(false);
          expect(result.errors.some(e => e.includes('wechat'))).toBe(true);
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: Missing scores should fail validation
     */
    it('should reject data missing scores field', () => {
      fc.assert(
        fc.property(invalidAssessmentMissingScoresArb, (data) => {
          const result = validateRequest(data);
          expect(result.valid).toBe(false);
          expect(result.errors.some(e => e.includes('scores'))).toBe(true);
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: Missing persona should fail validation
     */
    it('should reject data missing persona field', () => {
      fc.assert(
        fc.property(invalidAssessmentMissingPersonaArb, (data) => {
          const result = validateRequest(data);
          expect(result.valid).toBe(false);
          expect(result.errors.some(e => e.includes('persona'))).toBe(true);
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: Empty wechat should fail validation
     */
    it('should reject data with empty wechat', () => {
      fc.assert(
        fc.property(
          fc.record({
            wechat: fc.constantFrom('', '   ', '\t', '\n'),
            scores: validScoresArb,
            persona: validPersonaArb,
          }),
          (data) => {
            const result = validateRequest(data);
            expect(result.valid).toBe(false);
            expect(result.errors.some(e => e.includes('wechat'))).toBe(true);
          }
        ),
        { numRuns: 100 }
      );
    });

    /**
     * Property: Empty persona should fail validation
     */
    it('should reject data with empty persona', () => {
      fc.assert(
        fc.property(
          fc.record({
            wechat: validWechatArb,
            scores: validScoresArb,
            persona: fc.constantFrom('', '   ', '\t', '\n'),
          }),
          (data) => {
            const result = validateRequest(data);
            expect(result.valid).toBe(false);
            expect(result.errors.some(e => e.includes('persona'))).toBe(true);
          }
        ),
        { numRuns: 100 }
      );
    });

    /**
     * Property: Invalid scores (non-numeric) should fail validation
     */
    it('should reject data with non-numeric scores', () => {
      const invalidScoresArb = fc.record({
        R: fc.constantFrom('abc', null, undefined) as fc.Arbitrary<unknown>,
        E: fc.integer({ min: 0, max: 100 }),
        L: fc.integer({ min: 0, max: 100 }),
        F: fc.integer({ min: 0, max: 100 }),
      });

      fc.assert(
        fc.property(
          fc.record({
            wechat: validWechatArb,
            scores: invalidScoresArb as fc.Arbitrary<Scores>,
            persona: validPersonaArb,
          }),
          (data) => {
            const result = validateRequest(data);
            expect(result.valid).toBe(false);
            expect(result.errors.some(e => e.includes('scores'))).toBe(true);
          }
        ),
        { numRuns: 100 }
      );
    });

    /**
     * Property: null or undefined data should fail validation
     */
    it('should reject null or undefined data', () => {
      expect(validateRequest(null).valid).toBe(false);
      expect(validateRequest(undefined).valid).toBe(false);
      expect(validateRequest({}).valid).toBe(false);
    });
  });

  describe('Validation result structure', () => {
    /**
     * Property: Validation result always has valid and errors fields
     */
    it('should always return a result with valid boolean and errors array', () => {
      fc.assert(
        fc.property(fc.anything(), (data) => {
          const result = validateRequest(data);
          expect(typeof result.valid).toBe('boolean');
          expect(Array.isArray(result.errors)).toBe(true);
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: If valid is true, errors should be empty
     */
    it('should have empty errors array when valid is true', () => {
      fc.assert(
        fc.property(validAssessmentArb, (assessment) => {
          const result = validateRequest(assessment);
          if (result.valid) {
            expect(result.errors).toHaveLength(0);
          }
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: If valid is false, errors should not be empty
     */
    it('should have non-empty errors array when valid is false', () => {
      fc.assert(
        fc.property(invalidAssessmentMissingWechatArb, (data) => {
          const result = validateRequest(data);
          if (!result.valid) {
            expect(result.errors.length).toBeGreaterThan(0);
          }
        }),
        { numRuns: 100 }
      );
    });
  });
});
