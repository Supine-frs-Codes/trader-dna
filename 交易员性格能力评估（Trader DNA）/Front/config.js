/**
 * 前端配置模块
 * Requirements: 1.2, 6.1
 * 
 * 从环境配置读取 Supabase URL 和 API 端点地址。
 * 部署时替换为实际的 Supabase 项目 URL 和 Anon Key。
 * 注意：前端仅包含公开的 Supabase URL 和 Anon Key，不包含任何服务端密钥。
 */

const APP_CONFIG = {
  // Supabase 项目 URL（部署时替换为实际值）
  supabaseUrl: 'https://demncbnvfuwibhhnzehz.supabase.co',

  // Supabase 匿名密钥（公开，仅限客户端安全操作）
  supabaseAnonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRlbW5jYm52ZnV3aWJoaG56ZWh6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI1MzU5NTUsImV4cCI6MjA4ODExMTk1NX0.j5ovvRdd3b6zNwClY2TwcI3RsBWt36lKkHbM-rVdZOE',

  // Edge Function 提交端点
  get apiEndpoint() {
    return `${this.supabaseUrl}/functions/v1/submit-assessment`;
  },
};

// 启动时检查配置是否已替换
if (APP_CONFIG.supabaseUrl.includes('your-project')) {
  console.warn('[Trader DNA] ⚠️ Supabase URL 尚未配置，请修改 config.js 中的 supabaseUrl');
}
if (APP_CONFIG.supabaseAnonKey === 'your-anon-key') {
  console.warn('[Trader DNA] ⚠️ Supabase Anon Key 尚未配置，请修改 config.js 中的 supabaseAnonKey');
}
