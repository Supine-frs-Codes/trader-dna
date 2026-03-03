-- 添加 PDF 相关字段到 assessments 表
-- Migration: 002_add_pdf_fields

-- 添加 PDF 生成状态和 URL 字段
ALTER TABLE assessments
ADD COLUMN IF NOT EXISTS pdf_generated BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS pdf_url TEXT;

-- 添加索引以提高查询性能
CREATE INDEX IF NOT EXISTS idx_assessments_pdf_generated ON assessments(pdf_generated);

-- 添加注释
COMMENT ON COLUMN assessments.pdf_generated IS 'PDF 报告是否已生成';
COMMENT ON COLUMN assessments.pdf_url IS 'PDF 报告下载 URL（Supabase Storage 签名 URL）';
