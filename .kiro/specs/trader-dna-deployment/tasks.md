# Implementation Plan: Trader DNA Deployment

## Overview

本实现计划将德湃交易员 DNA 测评系统从本地开发环境迁移到云端部署。采用增量式开发，先完成核心数据流，再逐步添加第三方集成。

## Tasks

- [x] 1. Supabase 项目初始化与数据库设置
  - [x] 1.1 创建 Supabase 数据库迁移脚本
    - 创建 `supabase/migrations/001_create_assessments_table.sql`
    - 包含 assessments 表结构、索引和 RLS 策略
    - _Requirements: 2.1, 2.2, 2.4_

  - [x] 1.2 编写数据库 Schema 验证测试
    - 验证表结构和字段类型
    - _Requirements: 2.2_

- [x] 2. Edge Function 核心实现
  - [x] 2.1 创建 submit-assessment Edge Function
    - 创建 `supabase/functions/submit-assessment/index.ts`
    - 实现数据验证逻辑
    - 实现数据库写入逻辑
    - _Requirements: 5.1, 5.2, 5.4_

  - [x] 2.2 实现画像类型计算逻辑
    - 创建 `supabase/functions/submit-assessment/persona.ts`
    - 实现 calculatePersona 函数
    - 实现 generateReportId 函数
    - _Requirements: 5.3_

  - [x] 2.3 编写画像类型计算属性测试
    - **Property 3: 画像类型计算正确性**
    - **Validates: Requirements 5.3**

  - [x] 2.4 编写数据验证属性测试
    - **Property 2: 数据验证 - 必填字段检查**
    - **Validates: Requirements 5.2**

  - [x] 2.5 编写 API 响应格式属性测试
    - **Property 4: API 响应格式正确性**
    - **Validates: Requirements 5.5**

- [x] 3. Checkpoint - 核心功能验证
  - 确保 Edge Function 可以正确接收数据并写入数据库
  - 确保所有属性测试通过，如有问题请询问用户

- [x] 4. 飞书多维表格集成
  - [x] 4.1 实现飞书 API 服务
    - 创建 `supabase/functions/submit-assessment/feishu.ts`
    - 实现 getAccessToken 函数
    - 实现 addBitableRecord 函数
    - 实现重试机制
    - _Requirements: 3.1, 3.3, 3.4_

  - [x] 4.2 集成飞书服务到 Edge Function
    - 在 submit-assessment 中调用飞书同步
    - 更新数据库 feishu_synced 状态
    - _Requirements: 3.1, 3.2_

- [x] 5. 企业微信通知集成
  - [x] 5.1 实现企业微信通知服务
    - 创建 `supabase/functions/submit-assessment/wecom.ts`
    - 实现 buildWeComMessage 函数
    - 实现 sendNotification 函数
    - _Requirements: 4.1, 4.2_

  - [x] 5.2 实现紧急预警逻辑
    - 为"多巴胺枪手"画像添加预警标识
    - _Requirements: 4.3_

  - [x] 5.3 编写紧急预警属性测试
    - **Property 5: 紧急预警标识触发**
    - **Validates: Requirements 4.3**

  - [x] 5.4 集成企业微信服务到 Edge Function
    - 在 submit-assessment 中调用通知服务
    - 更新数据库 wecom_notified 状态
    - _Requirements: 4.1, 4.4_

- [x] 6. Checkpoint - 第三方集成验证
  - 确保飞书同步和企业微信通知正常工作
  - 确保所有属性测试通过，如有问题请询问用户

- [x] 7. 前端架构重构
  - [x] 7.1 创建前端配置模块
    - 创建 `Front/config.js`
    - 定义 Supabase URL 和 API 端点配置
    - _Requirements: 1.2, 6.1_

  - [x] 7.2 重构数据提交逻辑
    - 修改 `Front/assessment.html` 中的提交逻辑
    - 使用 Supabase JS 客户端或 fetch 调用 Edge Function
    - _Requirements: 1.5_

  - [x] 7.3 编写数据持久化 Round-Trip 测试
    - **Property 1: 数据持久化 Round-Trip**
    - **Validates: Requirements 2.3**

- [x] 8. 环境配置与部署准备
  - [x] 8.1 创建环境变量模板
    - 创建 `.env.example` 文件
    - 包含所有必要的环境变量
    - _Requirements: 6.2, 7.5_

  - [x] 8.2 创建 GitHub Actions 部署工作流
    - 创建 `.github/workflows/deploy.yml`
    - 配置前端自动部署到 GitHub Pages
    - _Requirements: 7.4_

  - [x] 8.3 编写部署文档
    - 创建 `DEPLOYMENT.md`
    - 包含完整的部署步骤说明
    - _Requirements: 7.1, 7.2_

- [x] 9. Final Checkpoint - 完整系统验证
  - 确保所有测试通过
  - 确保部署流程文档完整
  - 如有问题请询问用户

## Notes

- 所有任务均为必需，包括完整的属性测试覆盖
- 每个任务都引用了具体的需求条款以便追溯
- Checkpoints 用于验证阶段性成果
- 属性测试验证通用正确性属性
- 单元测试验证具体示例和边界情况
