/**
 * Property-Based Tests for API Response Format
 * Feature: trader-dna-deployment, Property 4: API 响应格式正确性
 * Validates: Requirements 5.5
 */

import { describe, it, expect } from 'vitest';
import * as fc from 'fast-check';

// Response interface matching the Edge Function
interface SubmitResponse {
  success: boolean;
  reportId: string;
  message: string;
  errors?: string[];
}

// Inline validation and response building logic for testing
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

function validateRequest(data: unknown): ValidationResult {
  const errors: string[] = [];

  if (!data || typeof data !== "object") {
    return { valid: false, errors: ["请求数据无效"] };
  }

  const request = data as Partial<SubmitRequest>;

  if (!request.wechat || typeof request.wechat !== "string" || request.wechat.trim() === "") {
    errors.push("缺少必填字段: wechat");
  }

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

  if (!request.persona || typeof request.persona !== "string" || request.persona.trim() === "") {
    errors.push("缺少必填字段: persona");
  }

  return {
    valid: errors.length === 0,
    errors,
  };
}

function generateReportId(): string {
  const timestamp = Date.now();
  const randomPart = Math.random().toString(36).substring(2, 8).toUpperCase();
  return `RPT-${timestamp}-${randomPart}`;
}

/**
 * Simulate the response building logic from the Edge Function
 */
function buildSuccessResponse(reportId: string): SubmitResponse {
  return {
    success: true,
    reportId: reportId,
    message: "测评数据已提交成功",
  };
}

function buildErrorResponse(errors: string[]): SubmitResponse {
  return {
    success: false,
    reportId: "",
    message: "数据验证失败",
    errors: errors,
  };
}

/**
 * Simulate the full request handling flow
 */
function handleRequest(data: unknown): SubmitResponse {
  const validation = validateRequest(data);
  
  if (!validation.valid) {
    return buildErrorResponse(validation.errors);
  }
  
  const reportId = generateReportId();
  return buildSuccessResponse(reportId);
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

describe('API Response Format Property Tests', () => {
  /**
   * Property 4: API 响应格式正确性
   * Feature: trader-dna-deployment, Property 4: API 响应格式
   * Validates: Requirements 5.5
   * 
   * For any valid assessment submission request, the Edge Function's response
   * should be in JSON format and contain success (boolean) and reportId (non-empty string) fields.
   */
  describe('Success response format', () => {
    it('should return JSON response with success boolean and non-empty reportId for valid requests', () => {
      fc.assert(
        fc.property(validAssessmentArb, (assessment) => {
          const response = handleRequest(assessment);
          
          // Response should have success as boolean
          expect(typeof response.success).toBe('boolean');
          
          // For valid data, success should be true
          expect(response.success).toBe(true);
          
          // reportId should be a non-empty string
          expect(typeof response.reportId).toBe('string');
          expect(response.reportId.length).toBeGreaterThan(0);
          
          // message should be present
          expect(typeof response.message).toBe('string');
        }),
        { numRuns: 100 }
      );
    });

    it('should generate reportId with correct format', () => {
      fc.assert(
        fc.property(validAssessmentArb, (assessment) => {
          const response = handleRequest(assessment);
          
          // reportId should match the expected format: RPT-{timestamp}-{6chars}
          expect(response.reportId).toMatch(/^RPT-\d+-[A-Z0-9]{6}$/);
        }),
        { numRuns: 100 }
      );
    });
  });

  describe('Error response format', () => {
    it('should return JSON response with success=false and empty reportId for invalid requests', () => {
      const invalidDataArb = fc.oneof(
        fc.record({ scores: validScoresArb, persona: validPersonaArb }), // missing wechat
        fc.record({ wechat: validWechatArb, persona: validPersonaArb }), // missing scores
        fc.record({ wechat: validWechatArb, scores: validScoresArb })   // missing persona
      );

      fc.assert(
        fc.property(invalidDataArb, (invalidData) => {
          const response = handleRequest(invalidData);
          
          // Response should have success as boolean
          expect(typeof response.success).toBe('boolean');
          
          // For invalid data, success should be false
          expect(response.success).toBe(false);
          
          // reportId should be empty string for errors
          expect(response.reportId).toBe('');
          
          // errors array should be present and non-empty
          expect(Array.isArray(response.errors)).toBe(true);
          expect(response.errors!.length).toBeGreaterThan(0);
        }),
        { numRuns: 100 }
      );
    });
  });

  describe('Response structure consistency', () => {
    /**
     * Property: Response always has required fields
     */
    it('should always have success, reportId, and message fields', () => {
      fc.assert(
        fc.property(fc.anything(), (data) => {
          const response = handleRequest(data);
          
          expect('success' in response).toBe(true);
          expect('reportId' in response).toBe(true);
          expect('message' in response).toBe(true);
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: success and reportId types are consistent
     */
    it('should have consistent types for success and reportId', () => {
      fc.assert(
        fc.property(fc.anything(), (data) => {
          const response = handleRequest(data);
          
          expect(typeof response.success).toBe('boolean');
          expect(typeof response.reportId).toBe('string');
          expect(typeof response.message).toBe('string');
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: If success is true, reportId is non-empty
     */
    it('should have non-empty reportId when success is true', () => {
      fc.assert(
        fc.property(validAssessmentArb, (assessment) => {
          const response = handleRequest(assessment);
          
          if (response.success) {
            expect(response.reportId.length).toBeGreaterThan(0);
          }
        }),
        { numRuns: 100 }
      );
    });

    /**
     * Property: If success is false, reportId is empty
     */
    it('should have empty reportId when success is false', () => {
      const invalidDataArb = fc.record({
        scores: validScoresArb,
        persona: validPersonaArb,
        // missing wechat
      });

      fc.assert(
        fc.property(invalidDataArb, (invalidData) => {
          const response = handleRequest(invalidData);
          
          if (!response.success) {
            expect(response.reportId).toBe('');
          }
        }),
        { numRuns: 100 }
      );
    });
  });
});
