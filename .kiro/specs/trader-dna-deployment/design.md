# Design Document

## Overview

本设计文档描述德湃交易员 DNA 测评系统的云端部署架构。系统采用 Jamstack 架构模式，前端部署为静态应用，后端使用 Supabase 提供的 PostgreSQL 数据库和 Edge Functions。数据流通过 Webhook 机制自动同步到飞书多维表格，并通过企业微信机器人发送实时通知。

### 架构图

```mermaid
graph TB
    subgraph "用户端"
        A[微信内置浏览器] --> B[静态前端<br/>GitHub Pages/Vercel]
    end
    
    subgraph "Supabase 云服务"
        B --> C[Edge Function<br/>/submit-assessment]
        C --> D[(PostgreSQL<br/>assessments 表)]
        C --> E[Database Trigger]
    end
    
    subgraph "第三方集成"
        E --> F[飞书多维表格 API]
        E --> G[企业微信 Webhook]
    end
    
    subgraph "运营端"
        F --> H[飞书多维表格<br/>数据管理]
        G --> I[企业微信群<br/>实时通知]
    end
```

## Architecture

### 技术栈选型

| 层级 | 技术选型 | 说明 |
|------|----------|------|
| 前端 | HTML + Tailwind CSS + Vanilla JS | 保持现有代码结构，最小化改动 |
| 托管 | GitHub Pages / Vercel | 免费静态托管，支持自定义域名 |
| 后端 | Supabase Edge Functions (Deno) | 无服务器函数，按需计费 |
| 数据库 | Supabase PostgreSQL | 托管数据库，内置 RLS 安全 |
| 飞书集成 | 飞书开放平台 API | 多维表格数据同步 |
| 通知 | 企业微信 Webhook | 群机器人消息推送 |

### 数据流设计

1. **用户完成测评** → 前端收集答案并计算分数
2. **提交数据** → 前端调用 Edge Function API
3. **数据持久化** → Edge Function 写入 Supabase 数据库
4. **触发同步** → Database Trigger 或 Edge Function 调用第三方 API
5. **飞书同步** → 数据写入飞书多维表格
6. **企业微信通知** → 发送消息到指定群聊

## Components and Interfaces

### 1. 静态前端 (Static Frontend)

**职责**: 展示测评问卷、收集用户答案、计算分数、展示结果

**接口**:
```typescript
// 配置接口
interface AppConfig {
  supabaseUrl: string;      // Supabase 项目 URL
  supabaseAnonKey: string;  // Supabase 匿名密钥
  apiEndpoint: string;      // Edge Function 端点
}

// 提交数据接口
interface AssessmentSubmission {
  wechat: string;           // 微信号
  scores: {
    R: number;              // 风险耐受度 0-100
    E: number;              // 执行力 0-100
    L: number;              // 逻辑深度 0-100
    F: number;              // 专注力 0-100
    A: number;              // 心态韧性 0-100
  };
  persona: string;          // 画像类型
  radarImage?: string;      // Base64 雷达图（可选）
  profileAnswers?: object;  // 前置题答案（可选）
}
```

### 2. Edge Function (submit-assessment)

**职责**: 接收测评数据、验证、存储、触发第三方集成

**端点**: `POST /functions/v1/submit-assessment`

**请求体**:
```typescript
interface SubmitRequest {
  wechat: string;
  scores: ScoreObject;
  persona: string;
  radarImage?: string;
  profileAnswers?: object;
}
```

**响应体**:
```typescript
interface SubmitResponse {
  success: boolean;
  reportId: string;
  message: string;
  errors?: string[];  // 部分失败时的错误信息
}
```

### 3. 飞书集成服务 (Feishu Service)

**职责**: 将测评数据同步到飞书多维表格

**接口**:
```typescript
interface FeishuService {
  // 获取访问令牌
  getAccessToken(): Promise<string>;
  
  // 添加记录到多维表格
  addBitableRecord(data: BitableRecord): Promise<boolean>;
}

interface BitableRecord {
  fields: {
    微信号: string;
    画像类型: string;
    风险分数: number;
    执行分数: number;
    逻辑分数: number;
    专注分数: number;
    心态分数: number;
    核心痛点: string;
    测评时间: number;  // Unix 时间戳
    报告ID: string;
  };
}
```

### 4. 企业微信通知服务 (WeCom Service)

**职责**: 发送测评完成通知到企业微信群

**接口**:
```typescript
interface WeComService {
  sendMarkdownMessage(content: string): Promise<boolean>;
}

interface WeComMessage {
  msgtype: "markdown";
  markdown: {
    content: string;
  };
}
```

## Data Models

### PostgreSQL 数据库表结构

```sql
-- 测评记录表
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

-- 创建索引
CREATE INDEX idx_assessments_wechat ON assessments(wechat);
CREATE INDEX idx_assessments_created_at ON assessments(created_at DESC);
CREATE INDEX idx_assessments_persona ON assessments(persona);

-- Row Level Security
ALTER TABLE assessments ENABLE ROW LEVEL SECURITY;

-- 允许 Edge Function 插入数据
CREATE POLICY "Allow insert from edge function" ON assessments
    FOR INSERT WITH CHECK (true);

-- 允许读取自己的数据（通过 report_id）
CREATE POLICY "Allow read by report_id" ON assessments
    FOR SELECT USING (true);
```

### 画像类型枚举

```typescript
type PersonaType = 
  | "无情交易机器"      // E >= 80 && R >= 70
  | "交易理论大师"      // L >= 80 && E < 30
  | "多巴胺枪手"        // E < 0 || R < 30
  | "无效努力老黄牛"    // F >= 85 && L >= 70
  | "交易小白·潜力股";  // 默认
```

### 画像配置数据

```typescript
interface PersonaConfig {
  subtitle: string;
  diagnosis: string;
  warning: string;
  advice: string;
  painPoints: string[];
  corePain: string;
  salesTactics: string[];
}

const PERSONA_DATA: Record<PersonaType, PersonaConfig> = {
  // 配置数据从现有 server.js 迁移
};
```



## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: 数据持久化 Round-Trip

*For any* 有效的测评数据（包含 wechat、scores、persona），将其提交到 Edge Function 后，应该能够从数据库中查询到相同的数据，且所有字段值保持一致。

**Validates: Requirements 2.3**

### Property 2: 数据验证 - 必填字段检查

*For any* 缺少必填字段（wechat、scores 或 persona）的请求数据，Edge Function 应该返回验证错误响应（success: false），且不会在数据库中创建记录。

**Validates: Requirements 5.2**

### Property 3: 画像类型计算正确性

*For any* 有效的分数组合（R、E、L、F 各在 0-100 范围内），画像类型的计算应该遵循以下规则：
- 若 E >= 80 且 R >= 70，则画像为"无情交易机器"
- 若 L >= 80 且 E < 30，则画像为"交易理论大师"
- 若 E < 0 或 R < 30，则画像为"多巴胺枪手"
- 若 F >= 85 且 L >= 70，则画像为"无效努力老黄牛"
- 否则，画像为"交易小白·潜力股"

**Validates: Requirements 5.3**

### Property 4: API 响应格式正确性

*For any* 有效的测评提交请求，Edge Function 的响应应该是 JSON 格式，且包含 success（布尔值）和 reportId（非空字符串）字段。

**Validates: Requirements 5.5**

### Property 5: 紧急预警标识触发

*For any* 画像类型为"多巴胺枪手"的测评数据，生成的企业微信通知消息应该包含紧急预警标识（如 "⚠️" 或 "紧急预警"）。

**Validates: Requirements 4.3**

## Error Handling

### 数据库错误处理

```typescript
// 数据库写入失败时的处理
try {
  await supabase.from('assessments').insert(data);
} catch (error) {
  console.error('Database write failed:', error);
  return {
    success: false,
    message: '数据保存失败，请稍后重试',
    errors: [error.message]
  };
}
```

### 飞书 API 错误处理

```typescript
// 飞书同步失败时的处理
async function syncToFeishu(data: AssessmentData): Promise<boolean> {
  const maxRetries = 3;
  let lastError: Error | null = null;
  
  for (let i = 0; i < maxRetries; i++) {
    try {
      await feishuService.addBitableRecord(data);
      // 更新数据库同步状态
      await supabase
        .from('assessments')
        .update({ feishu_synced: true })
        .eq('report_id', data.reportId);
      return true;
    } catch (error) {
      lastError = error;
      console.error(`Feishu sync attempt ${i + 1} failed:`, error);
      await sleep(1000 * (i + 1)); // 指数退避
    }
  }
  
  console.error('Feishu sync failed after retries:', lastError);
  return false;
}
```

### 企业微信通知错误处理

```typescript
// 企业微信通知失败时的处理
async function sendWeComNotification(data: AssessmentData): Promise<boolean> {
  try {
    const response = await fetch(WECOM_WEBHOOK_URL, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(buildWeComMessage(data))
    });
    
    if (!response.ok) {
      throw new Error(`WeCom API returned ${response.status}`);
    }
    
    // 更新数据库通知状态
    await supabase
      .from('assessments')
      .update({ wecom_notified: true })
      .eq('report_id', data.reportId);
    return true;
  } catch (error) {
    console.error('WeCom notification failed:', error);
    return false;
  }
}
```

### 部分失败处理策略

Edge Function 采用"尽力而为"策略：
1. 数据库写入是必须成功的步骤，失败则返回错误
2. 飞书同步和企业微信通知是可选步骤，失败不影响主流程
3. 响应中包含 errors 数组，记录所有失败的步骤

```typescript
interface SubmitResponse {
  success: boolean;
  reportId: string;
  message: string;
  errors?: string[];  // 记录部分失败的步骤
}
```

## Testing Strategy

### 测试框架选择

- **单元测试**: Vitest（兼容 Deno 和 Node.js）
- **属性测试**: fast-check（JavaScript 属性测试库）
- **集成测试**: Supabase 本地开发环境 + Mock 服务

### 单元测试

单元测试用于验证具体示例和边界情况：

1. **配置加载测试** - 验证环境变量正确读取
2. **数据库 Schema 测试** - 验证表结构符合预期
3. **API 端点测试** - 验证端点可访问
4. **错误处理测试** - 验证各种错误场景的处理

### 属性测试

属性测试用于验证通用规则，每个属性测试运行至少 100 次迭代：

```typescript
import { fc } from 'fast-check';

// Property 1: 数据持久化 Round-Trip
// Feature: trader-dna-deployment, Property 1: 数据持久化 Round-Trip
test.prop([validAssessmentArb])('assessment round-trip', async (assessment) => {
  const response = await submitAssessment(assessment);
  const stored = await getAssessmentByReportId(response.reportId);
  
  expect(stored.wechat).toBe(assessment.wechat);
  expect(stored.scores_r).toBe(assessment.scores.R);
  expect(stored.scores_e).toBe(assessment.scores.E);
  expect(stored.scores_l).toBe(assessment.scores.L);
  expect(stored.scores_f).toBe(assessment.scores.F);
  expect(stored.persona).toBe(assessment.persona);
});

// Property 2: 数据验证 - 必填字段检查
// Feature: trader-dna-deployment, Property 2: 数据验证
test.prop([invalidAssessmentArb])('invalid data rejected', async (invalidData) => {
  const response = await submitAssessment(invalidData);
  
  expect(response.success).toBe(false);
  // 验证数据库中没有创建记录
  const count = await countAssessments();
  expect(count).toBe(0);
});

// Property 3: 画像类型计算正确性
// Feature: trader-dna-deployment, Property 3: 画像类型计算
test.prop([scoresArb])('persona calculation', (scores) => {
  const persona = calculatePersona(scores);
  
  if (scores.E >= 80 && scores.R >= 70) {
    expect(persona).toBe('无情交易机器');
  } else if (scores.L >= 80 && scores.E < 30) {
    expect(persona).toBe('交易理论大师');
  } else if (scores.E < 0 || scores.R < 30) {
    expect(persona).toBe('多巴胺枪手');
  } else if (scores.F >= 85 && scores.L >= 70) {
    expect(persona).toBe('无效努力老黄牛');
  } else {
    expect(persona).toBe('交易小白·潜力股');
  }
});

// Property 4: API 响应格式正确性
// Feature: trader-dna-deployment, Property 4: API 响应格式
test.prop([validAssessmentArb])('response format', async (assessment) => {
  const response = await submitAssessment(assessment);
  
  expect(typeof response.success).toBe('boolean');
  expect(typeof response.reportId).toBe('string');
  expect(response.reportId.length).toBeGreaterThan(0);
});

// Property 5: 紧急预警标识触发
// Feature: trader-dna-deployment, Property 5: 紧急预警标识
test.prop([dopamineGunnerScoresArb])('emergency warning for dopamine gunner', (scores) => {
  const message = buildWeComMessage({
    wechat: 'test_user',
    scores,
    persona: '多巴胺枪手'
  });
  
  expect(message.markdown.content).toMatch(/⚠️|紧急预警|爆仓预警/);
});
```

### 测试数据生成器

```typescript
import { fc } from 'fast-check';

// 有效分数生成器
const scoresArb = fc.record({
  R: fc.integer({ min: 0, max: 100 }),
  E: fc.integer({ min: -10, max: 100 }), // E 可能为负
  L: fc.integer({ min: 0, max: 100 }),
  F: fc.integer({ min: 0, max: 100 }),
  A: fc.integer({ min: 0, max: 100 })
});

// 有效微信号生成器
const wechatArb = fc.stringOf(
  fc.constantFrom(...'abcdefghijklmnopqrstuvwxyz0123456789_'),
  { minLength: 6, maxLength: 20 }
);

// 有效测评数据生成器
const validAssessmentArb = fc.record({
  wechat: wechatArb,
  scores: scoresArb,
  persona: fc.constantFrom(
    '无情交易机器',
    '交易理论大师',
    '多巴胺枪手',
    '无效努力老黄牛',
    '交易小白·潜力股'
  )
});

// 无效测评数据生成器（缺少必填字段）
const invalidAssessmentArb = fc.oneof(
  fc.record({ scores: scoresArb, persona: fc.string() }), // 缺少 wechat
  fc.record({ wechat: wechatArb, persona: fc.string() }), // 缺少 scores
  fc.record({ wechat: wechatArb, scores: scoresArb })     // 缺少 persona
);

// 多巴胺枪手分数生成器
const dopamineGunnerScoresArb = fc.oneof(
  fc.record({
    R: fc.integer({ min: 0, max: 29 }), // R < 30
    E: fc.integer({ min: 0, max: 100 }),
    L: fc.integer({ min: 0, max: 100 }),
    F: fc.integer({ min: 0, max: 100 }),
    A: fc.integer({ min: 0, max: 100 })
  }),
  fc.record({
    R: fc.integer({ min: 0, max: 100 }),
    E: fc.integer({ min: -10, max: -1 }), // E < 0
    L: fc.integer({ min: 0, max: 100 }),
    F: fc.integer({ min: 0, max: 100 }),
    A: fc.integer({ min: 0, max: 100 })
  })
);
```

### 测试配置

```typescript
// vitest.config.ts
export default {
  test: {
    globals: true,
    environment: 'node',
    setupFiles: ['./tests/setup.ts'],
    testTimeout: 30000, // 属性测试可能需要更长时间
  }
};
```
