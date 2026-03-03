# Product: Trader DNA Assessment System (德湃交易员 DNA 测评系统)

A personality and capability assessment tool for traders. Users complete a questionnaire that evaluates them across five dimensions (RELFA):

- R: Risk Tolerance (风险耐受度) 0–100
- E: Execution (执行力) can be negative, up to 100
- L: Logic Depth (逻辑深度) 0–100
- F: Focus (专注力) 0–100
- A: Mental Resilience (心态韧性) 0–100, optional, defaults to avg of R+E

Based on scores, users are classified into one of five persona types with priority-ordered rules:
1. E ≥ 80 && R ≥ 70 → 无情交易机器
2. L ≥ 80 && E < 30 → 交易理论大师
3. E < 0 || R < 30 → 多巴胺枪手
4. F ≥ 85 && L ≥ 70 → 无效努力老黄牛
5. Default → 交易小白·潜力股

Each persona maps to sales tactics, pain points, and follow-up advice for the sales team.

The system integrates with:
- Feishu (飞书) Bitable for syncing assessment records
- WeCom (企业微信) webhooks for real-time sales team notifications
- Supabase for database storage and edge function hosting

Primary language of the product and its UI/content is Chinese (Simplified).
