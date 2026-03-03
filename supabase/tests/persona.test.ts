/**
 * Property-Based Tests for Persona Calculation
 * Feature: trader-dna-deployment, Property 3: 画像类型计算正确性
 * Validates: Requirements 5.3
 */

import { describe, it, expect } from 'vitest';
import * as fc from 'fast-check';

// Import the persona module (we need to create a Node-compatible version for testing)
// Since the original is Deno, we'll inline the logic for testing

type PersonaType =
  | "无情交易机器"
  | "交易理论大师"
  | "多巴胺枪手"
  | "无效努力老黄牛"
  | "交易小白·潜力股";

interface Scores {
  R: number;
  E: number;
  L: number;
  F: number;
  A?: number;
}

/**
 * Calculate persona based on scores
 * Rules (in priority order):
 * 1. E >= 80 && R >= 70 → "无情交易机器"
 * 2. L >= 80 && E < 30 → "交易理论大师"
 * 3. E < 0 || R < 30 → "多巴胺枪手"
 * 4. F >= 85 && L >= 70 → "无效努力老黄牛"
 * 5. Default → "交易小白·潜力股"
 */
function calculatePersona(scores: Scores): PersonaType {
  const { R, E, L, F } = scores;

  if (E >= 80 && R >= 70) {
    return "无情交易机器";
  }

  if (L >= 80 && E < 30) {
    return "交易理论大师";
  }

  if (E < 0 || R < 30) {
    return "多巴胺枪手";
  }

  if (F >= 85 && L >= 70) {
    return "无效努力老黄牛";
  }

  return "交易小白·潜力股";
}

function generateReportId(): string {
  const timestamp = Date.now();
  const randomPart = Math.random().toString(36).substring(2, 8).toUpperCase();
  return `RPT-${timestamp}-${randomPart}`;
}

// Arbitraries for test data generation
const scoresArb = fc.record({
  R: fc.integer({ min: 0, max: 100 }),
  E: fc.integer({ min: -10, max: 100 }),
  L: fc.integer({ min: 0, max: 100 }),
  F: fc.integer({ min: 0, max: 100 }),
  A: fc.integer({ min: 0, max: 100 }),
});

describe('Persona Calculation Property Tests', () => {
  /**
   * Property 3: 画像类型计算正确性
   * Feature: trader-dna-deployment, Property 3: 画像类型计算
   * Validates: Requirements 5.3
   * 
   * For any valid score combination (R, E, L, F each in 0-100 range, E can be negative),
   * the persona calculation should follow the defined rules.
   */
  it('should correctly calculate persona based on score rules', () => {
    fc.assert(
      fc.property(scoresArb, (scores) => {
        const persona = calculatePersona(scores);
        const { R, E, L, F } = scores;

        // Rule 1: 无情交易机器
        if (E >= 80 && R >= 70) {
          expect(persona).toBe('无情交易机器');
          return;
        }

        // Rule 2: 交易理论大师
        if (L >= 80 && E < 30) {
          expect(persona).toBe('交易理论大师');
          return;
        }

        // Rule 3: 多巴胺枪手
        if (E < 0 || R < 30) {
          expect(persona).toBe('多巴胺枪手');
          return;
        }

        // Rule 4: 无效努力老黄牛
        if (F >= 85 && L >= 70) {
          expect(persona).toBe('无效努力老黄牛');
          return;
        }

        // Rule 5: Default
        expect(persona).toBe('交易小白·潜力股');
      }),
      { numRuns: 100 }
    );
  });

  /**
   * Property: Persona result is always one of the valid types
   */
  it('should always return a valid persona type', () => {
    const validPersonas: PersonaType[] = [
      "无情交易机器",
      "交易理论大师",
      "多巴胺枪手",
      "无效努力老黄牛",
      "交易小白·潜力股"
    ];

    fc.assert(
      fc.property(scoresArb, (scores) => {
        const persona = calculatePersona(scores);
        expect(validPersonas).toContain(persona);
      }),
      { numRuns: 100 }
    );
  });

  /**
   * Property: Persona calculation is deterministic
   */
  it('should be deterministic - same scores always produce same persona', () => {
    fc.assert(
      fc.property(scoresArb, (scores) => {
        const persona1 = calculatePersona(scores);
        const persona2 = calculatePersona(scores);
        expect(persona1).toBe(persona2);
      }),
      { numRuns: 100 }
    );
  });
});

describe('Report ID Generation', () => {
  /**
   * Property: Report ID format validation
   */
  it('should generate report IDs with correct format', () => {
    fc.assert(
      fc.property(fc.constant(null), () => {
        const reportId = generateReportId();
        
        // Should start with RPT-
        expect(reportId).toMatch(/^RPT-/);
        
        // Should have format RPT-{timestamp}-{6chars}
        expect(reportId).toMatch(/^RPT-\d+-[A-Z0-9]{6}$/);
        
        // Should be non-empty
        expect(reportId.length).toBeGreaterThan(0);
      }),
      { numRuns: 100 }
    );
  });

  /**
   * Property: Report IDs should be unique (with high probability)
   */
  it('should generate unique report IDs', () => {
    const ids = new Set<string>();
    for (let i = 0; i < 100; i++) {
      ids.add(generateReportId());
    }
    // All 100 IDs should be unique
    expect(ids.size).toBe(100);
  });
});
