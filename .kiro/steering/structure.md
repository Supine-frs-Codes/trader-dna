# Project Structure

```
.
├── .github/workflows/deploy.yml    # GitHub Pages deployment workflow
├── .kiro/
│   ├── specs/                      # Feature specs (requirements, design, tasks)
│   └── steering/                   # Steering rules for AI assistants
├── supabase/                       # Backend: Supabase project
│   ├── functions/
│   │   └── submit-assessment/      # Edge function (Deno/TypeScript)
│   │       ├── index.ts            # Main handler: CORS, validation, DB insert, orchestration
│   │       ├── persona.ts          # Persona calculation logic, report ID generation, persona config data
│   │       ├── feishu.ts           # Feishu Bitable sync (auth + record insert + retry)
│   │       └── wecom.ts            # WeCom webhook notification (message builder + sender)
│   ├── migrations/
│   │   └── 001_create_assessments_table.sql  # Database schema
│   ├── tests/                      # Vitest tests (Node environment)
│   │   ├── persona.test.ts         # PBT for persona calculation rules
│   │   ├── validation.test.ts      # PBT for request validation
│   │   ├── schema.test.ts          # Schema structure assertions
│   │   ├── wecom.test.ts           # WeCom message building tests
│   │   ├── api-response.test.ts    # API response format tests
│   │   └── round-trip.test.ts      # Round-trip integration tests
│   ├── package.json
│   └── vitest.config.ts
├── 交易员性格能力评估（Trader DNA）/  # Original project (contains frontend)
│   └── Front/
│       ├── assessment.html         # Assessment questionnaire page
│       ├── result.html             # Results display page
│       ├── sample.html             # Sample/demo page
│       ├── config.js               # Supabase URL/key config (placeholder values)
│       ├── calculator.js           # Client-side persona calculation
│       ├── data/questions.json     # Question bank
│       └── docs/                   # Original design documents (Chinese)
└── DEPLOYMENT.md                   # Full deployment guide
```

## Key Conventions
- Edge function modules are co-located in `supabase/functions/submit-assessment/`
- Each module has a single responsibility (validation, persona, feishu, wecom)
- Tests duplicate edge function logic because tests run in Node, not Deno
- Code comments reference requirement IDs (e.g., `Requirements: 5.2`)
- All user-facing strings and comments are in Chinese
- Database column names use snake_case; TypeScript uses camelCase
- Scores use single-letter keys: R, E, L, F, A
