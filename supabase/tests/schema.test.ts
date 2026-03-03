import { describe, it, expect } from 'vitest';
import { readFileSync } from 'fs';
import { join } from 'path';

/**
 * Database Schema Validation Tests
 * Requirements: 2.2 - Validates table structure and field types
 */
describe('Database Schema Validation', () => {
  const migrationPath = join(__dirname, '../migrations/001_create_assessments_table.sql');
  const migrationSQL = readFileSync(migrationPath, 'utf-8');

  describe('assessments table structure', () => {
    it('should create assessments table', () => {
      expect(migrationSQL).toContain('CREATE TABLE assessments');
    });

    it('should have id as UUID primary key', () => {
      expect(migrationSQL).toMatch(/id\s+UUID\s+PRIMARY KEY/i);
    });

    it('should have report_id as unique non-null varchar', () => {
      expect(migrationSQL).toMatch(/report_id\s+VARCHAR\(\d+\)\s+UNIQUE\s+NOT NULL/i);
    });

    it('should have wechat as non-null varchar', () => {
      expect(migrationSQL).toMatch(/wechat\s+VARCHAR\(\d+\)\s+NOT NULL/i);
    });

    it('should have scores_r with check constraint 0-100', () => {
      expect(migrationSQL).toMatch(/scores_r\s+INTEGER\s+NOT NULL\s+CHECK\s*\(\s*scores_r\s*>=\s*0\s+AND\s+scores_r\s*<=\s*100\s*\)/i);
    });

    it('should have scores_e with check constraint 0-100', () => {
      expect(migrationSQL).toMatch(/scores_e\s+INTEGER\s+NOT NULL\s+CHECK\s*\(\s*scores_e\s*>=\s*0\s+AND\s+scores_e\s*<=\s*100\s*\)/i);
    });

    it('should have scores_l with check constraint 0-100', () => {
      expect(migrationSQL).toMatch(/scores_l\s+INTEGER\s+NOT NULL\s+CHECK\s*\(\s*scores_l\s*>=\s*0\s+AND\s+scores_l\s*<=\s*100\s*\)/i);
    });

    it('should have scores_f with check constraint 0-100', () => {
      expect(migrationSQL).toMatch(/scores_f\s+INTEGER\s+NOT NULL\s+CHECK\s*\(\s*scores_f\s*>=\s*0\s+AND\s+scores_f\s*<=\s*100\s*\)/i);
    });

    it('should have scores_a with check constraint 0-100', () => {
      expect(migrationSQL).toMatch(/scores_a\s+INTEGER\s+NOT NULL\s+CHECK\s*\(\s*scores_a\s*>=\s*0\s+AND\s+scores_a\s*<=\s*100\s*\)/i);
    });

    it('should have persona as non-null varchar', () => {
      expect(migrationSQL).toMatch(/persona\s+VARCHAR\(\d+\)\s+NOT NULL/i);
    });

    it('should have radar_image as TEXT', () => {
      expect(migrationSQL).toMatch(/radar_image\s+TEXT/i);
    });

    it('should have profile_answers as JSONB', () => {
      expect(migrationSQL).toMatch(/profile_answers\s+JSONB/i);
    });

    it('should have feishu_synced as BOOLEAN with default FALSE', () => {
      expect(migrationSQL).toMatch(/feishu_synced\s+BOOLEAN\s+DEFAULT\s+FALSE/i);
    });

    it('should have wecom_notified as BOOLEAN with default FALSE', () => {
      expect(migrationSQL).toMatch(/wecom_notified\s+BOOLEAN\s+DEFAULT\s+FALSE/i);
    });

    it('should have created_at as TIMESTAMPTZ with default NOW()', () => {
      expect(migrationSQL).toMatch(/created_at\s+TIMESTAMPTZ\s+DEFAULT\s+NOW\(\)/i);
    });

    it('should have updated_at as TIMESTAMPTZ with default NOW()', () => {
      expect(migrationSQL).toMatch(/updated_at\s+TIMESTAMPTZ\s+DEFAULT\s+NOW\(\)/i);
    });
  });

  describe('indexes', () => {
    it('should create index on wechat column', () => {
      expect(migrationSQL).toContain('CREATE INDEX idx_assessments_wechat ON assessments(wechat)');
    });

    it('should create index on created_at column', () => {
      expect(migrationSQL).toContain('CREATE INDEX idx_assessments_created_at ON assessments(created_at DESC)');
    });

    it('should create index on persona column', () => {
      expect(migrationSQL).toContain('CREATE INDEX idx_assessments_persona ON assessments(persona)');
    });
  });

  describe('Row Level Security (RLS)', () => {
    it('should enable RLS on assessments table', () => {
      expect(migrationSQL).toContain('ALTER TABLE assessments ENABLE ROW LEVEL SECURITY');
    });

    it('should create insert policy for edge function', () => {
      expect(migrationSQL).toMatch(/CREATE POLICY\s+"Allow insert[^"]*"\s+ON assessments[\s\S]*FOR INSERT/i);
    });

    it('should create select policy for reading data', () => {
      expect(migrationSQL).toMatch(/CREATE POLICY\s+"Allow read[^"]*"\s+ON assessments[\s\S]*FOR SELECT/i);
    });
  });
});
