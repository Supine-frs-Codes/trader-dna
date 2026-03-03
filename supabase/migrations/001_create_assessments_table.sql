-- 测评记录表
-- Requirements: 2.1, 2.2, 2.4

CREATE TABLE assessments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_id VARCHAR(50) UNIQUE NOT NULL,
    wechat VARCHAR(50) NOT NULL,
    scores_r INTEGER NOT NULL CHECK (scores_r >= 0 AND scores_r <= 100),
    scores_e INTEGER NOT NULL CHECK (scores_e >= 0 AND scores_e <= 100),
    scores_l INTEGER NOT NULL CHECK (scores_l >= 0 AND scores_l <= 100),
    scores_f INTEGER NOT NULL CHECK (scores_f >= 0 AND scores_f <= 100),
    scores_a INTEGER NOT NULL CHECK (scores_a >= 0 AND scores_a <= 100),
    persona VARCHAR(50) NOT NULL,
    radar_image TEXT,
    profile_answers JSONB,
    feishu_synced BOOLEAN DEFAULT FALSE,
    wecom_notified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 创建索引以优化查询性能
CREATE INDEX idx_assessments_wechat ON assessments(wechat);
CREATE INDEX idx_assessments_created_at ON assessments(created_at DESC);
CREATE INDEX idx_assessments_persona ON assessments(persona);
CREATE INDEX idx_assessments_report_id ON assessments(report_id);

-- 启用 Row Level Security (RLS)
ALTER TABLE assessments ENABLE ROW LEVEL SECURITY;

-- 允许 Edge Function 插入数据（通过 service_role key）
CREATE POLICY "Allow insert from edge function" ON assessments
    FOR INSERT WITH CHECK (true);

-- 允许读取数据（通过 report_id 查询）
CREATE POLICY "Allow read by report_id" ON assessments
    FOR SELECT USING (true);

-- 允许更新同步状态
CREATE POLICY "Allow update sync status" ON assessments
    FOR UPDATE USING (true);

-- 创建更新时间触发器函数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 创建触发器，自动更新 updated_at 字段
CREATE TRIGGER update_assessments_updated_at
    BEFORE UPDATE ON assessments
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 添加表注释
COMMENT ON TABLE assessments IS '德湃交易员 DNA 测评记录表';
COMMENT ON COLUMN assessments.id IS '主键 UUID';
COMMENT ON COLUMN assessments.report_id IS '报告唯一标识符';
COMMENT ON COLUMN assessments.wechat IS '用户微信号';
COMMENT ON COLUMN assessments.scores_r IS '风险耐受度分数 (0-100)';
COMMENT ON COLUMN assessments.scores_e IS '执行力分数 (0-100)';
COMMENT ON COLUMN assessments.scores_l IS '逻辑深度分数 (0-100)';
COMMENT ON COLUMN assessments.scores_f IS '专注力分数 (0-100)';
COMMENT ON COLUMN assessments.scores_a IS '心态韧性分数 (0-100)';
COMMENT ON COLUMN assessments.persona IS '画像类型';
COMMENT ON COLUMN assessments.radar_image IS 'Base64 编码的雷达图';
COMMENT ON COLUMN assessments.profile_answers IS '前置题答案 JSON';
COMMENT ON COLUMN assessments.feishu_synced IS '是否已同步到飞书';
COMMENT ON COLUMN assessments.wecom_notified IS '是否已发送企业微信通知';
COMMENT ON COLUMN assessments.created_at IS '创建时间';
COMMENT ON COLUMN assessments.updated_at IS '更新时间';
