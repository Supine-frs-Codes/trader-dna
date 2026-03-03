# Requirements Document

## Introduction

本文档定义了德湃交易员 DNA 性格能力评估系统的部署与自动化集成需求。系统需要从当前的本地开发环境迁移到云端部署（Supabase + GitHub Pages/Vercel），并实现数据自动同步到飞书多维表格、企业微信通知等自动化功能。

## Glossary

- **Assessment_System**: 德湃交易员 DNA 测评系统，包含前端问卷、后端 API 和数据存储
- **Supabase**: 开源的 Firebase 替代方案，提供 PostgreSQL 数据库、认证和实时订阅功能
- **Feishu_Bitable**: 飞书多维表格，用于存储和管理测评数据
- **WeCom_Bot**: 企业微信机器人，用于发送通知消息
- **Edge_Function**: Supabase Edge Functions，用于执行服务端逻辑
- **Static_Frontend**: 部署在 GitHub Pages 或 Vercel 上的静态前端应用
- **Webhook**: HTTP 回调机制，用于系统间的实时数据推送

## Requirements

### Requirement 1: 前端架构重构

**User Story:** As a 开发者, I want 将前端代码重构为可部署的静态应用, so that 可以部署到 GitHub Pages 或 Vercel 等静态托管平台。

#### Acceptance Criteria

1. THE Static_Frontend SHALL 使用纯 HTML/CSS/JavaScript 或轻量级框架构建，无需服务端渲染
2. WHEN 前端应用加载时, THE Static_Frontend SHALL 从配置文件或环境变量读取 API 端点地址
3. THE Static_Frontend SHALL 保留现有的视觉设计规范（机构红 #D32F2F、德湃金 #D4AF37）
4. THE Static_Frontend SHALL 支持响应式布局，适配移动端微信内置浏览器
5. WHEN 用户完成测评后, THE Static_Frontend SHALL 将数据通过 HTTPS 发送到后端 API

### Requirement 2: Supabase 数据库集成

**User Story:** As a 系统管理员, I want 使用 Supabase 作为数据库后端, so that 可以获得托管的 PostgreSQL 数据库和实时功能。

#### Acceptance Criteria

1. THE Assessment_System SHALL 在 Supabase 中创建 assessments 表存储测评数据
2. THE assessments 表 SHALL 包含以下字段：id, report_id, wechat, scores_r, scores_e, scores_l, scores_f, scores_a, persona, radar_image, created_at
3. WHEN 用户提交测评时, THE Assessment_System SHALL 将数据插入 Supabase 数据库
4. THE Assessment_System SHALL 使用 Supabase Row Level Security (RLS) 保护数据安全
5. IF 数据库写入失败, THEN THE Assessment_System SHALL 返回错误信息并记录日志

### Requirement 3: 飞书多维表格同步

**User Story:** As a 运营人员, I want 测评数据自动同步到飞书多维表格, so that 可以在飞书中查看和管理所有客户数据。

#### Acceptance Criteria

1. WHEN 新的测评数据写入数据库后, THE Assessment_System SHALL 自动将数据推送到飞书多维表格
2. THE Feishu_Bitable 记录 SHALL 包含：微信号、画像类型、R/E/L/F/A 分数、核心痛点、测评时间、报告链接
3. WHEN 飞书 API 调用失败时, THE Assessment_System SHALL 记录失败日志并支持重试机制
4. THE Assessment_System SHALL 使用飞书开放平台 API 进行数据同步
5. THE Assessment_System SHALL 支持配置飞书 App ID、App Secret 和多维表格 ID

### Requirement 4: 企业微信通知

**User Story:** As a 销售助理, I want 在客户完成测评后收到企业微信通知, so that 可以及时跟进高价值客户。

#### Acceptance Criteria

1. WHEN 新的测评数据写入数据库后, THE WeCom_Bot SHALL 发送通知消息到指定群聊
2. THE 通知消息 SHALL 包含：微信号、画像类型、核心痛点、首攻话术建议、五维得分
3. WHEN 画像类型为"多巴胺枪手"时, THE WeCom_Bot SHALL 在消息中添加紧急预警标识
4. IF 企业微信 API 调用失败, THEN THE Assessment_System SHALL 记录失败日志
5. THE Assessment_System SHALL 支持配置企业微信 Webhook URL

### Requirement 5: Edge Function 后端服务

**User Story:** As a 开发者, I want 使用 Supabase Edge Functions 处理业务逻辑, so that 无需维护独立的后端服务器。

#### Acceptance Criteria

1. THE Edge_Function SHALL 提供 /submit-assessment 端点接收测评数据
2. WHEN 收到测评数据时, THE Edge_Function SHALL 验证数据完整性（wechat、scores、persona 必填）
3. THE Edge_Function SHALL 计算画像类型并生成报告 ID
4. WHEN 数据验证通过后, THE Edge_Function SHALL 依次执行：写入数据库、同步飞书、发送企业微信通知
5. THE Edge_Function SHALL 返回 JSON 格式的响应，包含 success 状态和 report_id
6. IF 任何步骤失败, THEN THE Edge_Function SHALL 返回错误信息但不影响已完成的步骤

### Requirement 6: 环境配置与安全

**User Story:** As a 系统管理员, I want 通过环境变量管理敏感配置, so that 可以安全地部署到不同环境。

#### Acceptance Criteria

1. THE Assessment_System SHALL 从环境变量读取所有敏感配置（API Keys、Webhook URLs）
2. THE Assessment_System SHALL 支持以下环境变量：SUPABASE_URL、SUPABASE_ANON_KEY、FEISHU_APP_ID、FEISHU_APP_SECRET、FEISHU_BITABLE_ID、WECOM_WEBHOOK_URL
3. WHEN 必要的环境变量缺失时, THE Assessment_System SHALL 在启动时输出警告日志
4. THE Static_Frontend SHALL 仅包含公开的 Supabase URL 和 Anon Key，不包含任何服务端密钥
5. THE Edge_Function SHALL 使用 Supabase Secrets 存储敏感配置

### Requirement 7: 部署流程

**User Story:** As a 开发者, I want 有清晰的部署流程文档, so that 可以快速将系统部署到生产环境。

#### Acceptance Criteria

1. THE Assessment_System SHALL 提供 README 文档说明部署步骤
2. THE 部署流程 SHALL 包含：Supabase 项目创建、数据库表创建、Edge Function 部署、前端部署
3. THE Assessment_System SHALL 提供数据库迁移脚本（SQL）
4. WHEN 使用 GitHub Pages 部署时, THE Static_Frontend SHALL 支持通过 GitHub Actions 自动部署
5. THE Assessment_System SHALL 提供环境变量配置模板文件（.env.example）
