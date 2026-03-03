/**
 * 德湃交易员 DNA 测评系统 - 增强版后端服务
 * Node.js + Express + Puppeteer + Webhook
 */

const express = require('express');
const cors = require('cors');
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const Handlebars = require('handlebars');

const app = express();
const PORT = process.env.PORT || 3000;
const SERVER_IP = process.env.SERVER_IP || 'localhost';

// 中间件
app.use(cors());
app.use(express.json({ limit: '10mb' })); // 增大限制以支持 Base64 图片
app.use('/reports', express.static(path.join(__dirname, 'reports')));

// 数据库文件路径
const DB_FILE = path.join(__dirname, 'data', 'assessments.json');

// 企业微信 Webhook URL（替换为您的实际 Webhook 地址）
const WECHAT_WEBHOOK_URL = process.env.WEBHOOK_URL || 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=YOUR_WEBHOOK_KEY';

// ============== 画像数据配置（含销售话术） ==============
const PERSONA_DATA = {
    "无情交易机器": {
        subtitle: "近量化级选手 | R-E 双高",
        diagnosis: "您的交易 DNA 展现出极强的系统一致性和执行纪律。您具备职业交易员的核心素质：冷静、理性、高执行力。",
        warning: "当前瓶颈：资金规模限制了您的策略发挥空间。",
        advice: "建议申请德湃实盘考试资格，解锁更大资金池操作权限，让您的策略在更大舞台发挥价值。",
        painPoints: [
            "策略有效但资金规模受限，无法最大化收益",
            "缺乏机构级风控工具支持",
            "市场波动时难以快速调动足够流动性"
        ],
        corePain: "资金规模限制策略发挥",
        salesTactics: [
            "【首攻话术】您好！看到您的测评结果，执行力和风控都是顶级水平，这种DNA不操作大资金是行业的损失。德湃正在招募这样的选手，有兴趣了解实盘考试吗？",
            "强推考试盘资格，强调其交易DNA适合操作大资金",
            "引导加入VIP私教课程，1对1优化交易系统"
        ]
    },
    "交易理论大师": {
        subtitle: "理论王者 | 实战青铜",
        diagnosis: "您拥有深厚的市场认知和逻辑分析能力，理论功底扎实。",
        warning: "核心问题：存在严重的「知行不合一」症状。理论完美，但下单时的执行胆怯正在吞噬您的利润。",
        advice: "您需要的不是更多理论知识，而是心理突破训练。德湃知行合一强化营专门针对此类问题设计。",
        painPoints: [
            "看对方向却不敢重仓，错失大行情",
            "复盘时后悔，实盘时恐惧，陷入恶性循环",
            "理论和实战之间存在难以逾越的心理鸿沟"
        ],
        corePain: "知行不合一，执行胆怯",
        salesTactics: [
            "【首攻话术】您好！测评显示您理论功底很扎实，但'知行合一'分数偏低。很多高手都卡在这儿，德湃有专门的心理突破训练营，想了解一下吗？",
            "扎心指出知行不合一问题，引发共鸣",
            "推荐知行合一强化训练营，直击痛点"
        ]
    },
    "多巴胺枪手": {
        subtitle: "⚠️ 爆仓预警 | 情绪失控",
        diagnosis: "【紧急预警】您的交易 DNA 检测到高风险特征！多巴胺驱动型交易者，情绪波动大于理性判断。",
        warning: "您追求交易带来的刺激感，而非稳定收益。历史数据显示，此类画像在 6 个月内爆仓概率高达 78%。",
        advice: "在账户归零前，必须立即建立强制风控机制。德湃风控止损手册是您的救命稻草。",
        painPoints: [
            "频繁交易，手续费吞噬利润",
            "止损形同虚设，抗单成瘾",
            "情绪主导决策，理性完全失控"
        ],
        corePain: "爆仓高危，情绪失控",
        salesTactics: [
            "【首攻话术】⚠️ 紧急！您的测评触发了我们的爆仓预警系统。78%同类画像在6个月内清零，但还有机会！我这边有一份《强制止损手册》，能帮您踩住刹车，现在发给您？",
            "红色高亮爆仓预警，制造紧迫感",
            "推荐风控强制止损手册，强调止损纪律"
        ]
    },
    "无效努力老黄牛": {
        subtitle: "努力型 | 效率低下",
        diagnosis: "您是一位勤奋的交易者，但努力方向存在偏差。您花费大量时间复盘，却始终无法看清市场底层逻辑。",
        warning: "核心问题：缺乏结构化思维，复盘效率极低。您需要的不是更多的努力，而是一套正确的方法论。",
        advice: "德湃结构化复盘指南将彻底改变您的学习方式，让每一次复盘都有价值。",
        painPoints: [
            "每天复盘 3 小时，但账户依然亏损",
            "无法识别机构资金流向，被庄家反复收割",
            "交易系统碎片化，缺乏闭环逻辑"
        ],
        corePain: "复盘低效，方法论缺失",
        salesTactics: [
            "【首攻话术】您好！看得出您很努力，但测评显示复盘效率分偏低。很多人复盘3小时不如别人30分钟，关键是方法论。我有一份《结构化复盘指南》，要不要发您参考？",
            "指出复盘效率低下问题",
            "推荐结构化复盘效率指南"
        ]
    },
    "交易小白·潜力股": {
        subtitle: "新手画像 | 潜力待开发",
        diagnosis: "您是一张纯净的白纸，这是最好的起点。没有错误的肌肉记忆，没有需要纠正的坏习惯。",
        warning: "可塑性极强，但缺乏系统化学习路径容易走弯路。",
        advice: "跟随德湃职业路径图，避开 90% 的新手陷阱，从第一天起就走在正确的道路上。",
        painPoints: [
            "缺乏系统化学习路径，容易走弯路",
            "信息过载，难以分辨有效策略",
            "没有导师指引，试错成本极高"
        ],
        corePain: "缺乏系统路径，容易走弯路",
        salesTactics: [
            "【首攻话术】您好！恭喜您迈出第一步！测评显示您是'潜力股'画像，白纸是最好的开始。我这边有一份《新手职业路径图》，专门帮萌新避坑的，发给您看看？",
            "强调白纸优势，建立信心",
            "推荐新手职业路径图课程"
        ]
    }
};

// ============== 工具函数 ==============

function ensureDir(dirPath) {
    if (!fs.existsSync(dirPath)) {
        fs.mkdirSync(dirPath, { recursive: true });
    }
}

function readDB() {
    ensureDir(path.dirname(DB_FILE));
    if (!fs.existsSync(DB_FILE)) {
        fs.writeFileSync(DB_FILE, JSON.stringify([], null, 2));
    }
    return JSON.parse(fs.readFileSync(DB_FILE, 'utf-8'));
}

function writeDB(data) {
    ensureDir(path.dirname(DB_FILE));
    fs.writeFileSync(DB_FILE, JSON.stringify(data, null, 2));
}

function generateReportId() {
    return `RPT-${Date.now()}-${Math.random().toString(36).substr(2, 6).toUpperCase()}`;
}

// ============== Webhook 通知（含首攻话术） ==============
async function sendWebhookNotification(assessment, pdfFileName) {
    const personaData = PERSONA_DATA[assessment.persona] || PERSONA_DATA["交易小白·潜力股"];
    const firstTactic = personaData.salesTactics[0] || "暂无话术";
    const downloadUrl = `http://${SERVER_IP}:${PORT}/reports/${pdfFileName}`;

    const message = {
        msgtype: "markdown",
        markdown: {
            content: `## 🚨 新用户预警！\n\n` +
                `**微信号**: ${assessment.wechat}\n\n` +
                `**判定画像**: <font color="warning">${assessment.persona}</font>\n` +
                `**核心痛点**: ${personaData.corePain}\n\n` +
                `---\n\n` +
                `**📢 加人首攻话术建议**:\n` +
                `> ${firstTactic}\n\n` +
                `---\n\n` +
                `**五维得分**:\n` +
                `- 风险管理 (R): ${assessment.scores.R}\n` +
                `- 执行纪律 (E): ${assessment.scores.E}\n` +
                `- 逻辑深度 (L): ${assessment.scores.L}\n` +
                `- 专注反思 (F): ${assessment.scores.F}\n` +
                `- 心态韧性 (A): ${assessment.scores.A || Math.round((assessment.scores.R + assessment.scores.E) / 2)}\n\n` +
                `**📄 报告下载**: [点击下载PDF](${downloadUrl})\n\n` +
                `**⏰ 测评时间**: ${new Date(assessment.timestamp).toLocaleString('zh-CN')}\n\n` +
                `> 请立即跟进！🔥`
        }
    };

    try {
        const response = await fetch(WECHAT_WEBHOOK_URL, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(message)
        });
        const result = await response.json();
        console.log('✅ Webhook 通知发送成功:', result);
        return true;
    } catch (error) {
        console.error('❌ Webhook 通知发送失败:', error.message);
        return false;
    }
}

// ============== PDF 生成引擎 ==============
async function generatePDFReport(assessment) {
    const templatePath = path.join(__dirname, 'templates', 'report-template.html');
    const templateSource = fs.readFileSync(templatePath, 'utf-8');
    const template = Handlebars.compile(templateSource);

    const personaData = PERSONA_DATA[assessment.persona] || PERSONA_DATA["交易小白·潜力股"];
    const A = assessment.scores.A || Math.round((assessment.scores.R + assessment.scores.E) / 2);

    const htmlContent = template({
        wechat: assessment.wechat,
        persona: assessment.persona,
        subtitle: personaData.subtitle,
        R: Math.round(assessment.scores.R),
        E: Math.round(assessment.scores.E),
        L: Math.round(assessment.scores.L),
        F: Math.round(assessment.scores.F),
        A: A,
        diagnosis: personaData.diagnosis,
        warning: personaData.warning,
        advice: personaData.advice,
        painPoints: personaData.painPoints,
        salesTactics: personaData.salesTactics.slice(1), // 排除首攻话术
        radarImage: assessment.radarImage || '', // Base64 雷达图
        timestamp: assessment.timestamp,
        reportDate: new Date().toLocaleDateString('zh-CN'),
        reportId: assessment.reportId
    });

    // 使用 Puppeteer 生成 PDF
    const browser = await puppeteer.launch({
        headless: 'new',
        args: ['--no-sandbox', '--disable-setuid-sandbox']
    });
    const page = await browser.newPage();
    await page.setContent(htmlContent, { waitUntil: 'networkidle0' });

    ensureDir(path.join(__dirname, 'reports'));
    const dateStr = new Date().toISOString().split('T')[0];
    const safeWechat = assessment.wechat.replace(/[^a-zA-Z0-9\u4e00-\u9fa5]/g, '_');
    const fileName = `[德湃审计]_${safeWechat}_${dateStr}.pdf`;
    const filePath = path.join(__dirname, 'reports', fileName);

    await page.pdf({
        path: filePath,
        format: 'A4',
        printBackground: true,
        margin: { top: '15mm', bottom: '15mm', left: '10mm', right: '10mm' }
    });

    await browser.close();
    console.log('✅ PDF 报告生成成功:', fileName);
    return fileName;
}

// ============== API 路由 ==============

// 健康检查
app.get('/api/health', (req, res) => {
    res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// 提交测评数据（增强版）
app.post('/api/submit-assessment', async (req, res) => {
    try {
        const { wechat, scores, persona, radarImage } = req.body;

        // 验证必填字段
        if (!wechat || !scores || !persona) {
            return res.status(400).json({ error: '缺少必填字段：wechat, scores, persona' });
        }

        // 生成唯一报告 ID
        const reportId = generateReportId();

        // 构建数据记录
        const assessment = {
            id: Date.now().toString(),
            reportId,
            wechat,
            scores: {
                R: Math.round(scores.R || 0),
                E: Math.round(scores.E || 0),
                L: Math.round(scores.L || 0),
                F: Math.round(scores.F || 0),
                A: Math.round(scores.A || (scores.R + scores.E) / 2)
            },
            persona,
            radarImage: radarImage || null,
            timestamp: new Date().toISOString(),
            pdfGenerated: false,
            pdfFileName: null,
            webhookSent: false
        };

        // 写入数据库
        const db = readDB();
        db.push(assessment);
        writeDB(db);
        console.log('✅ 数据已写入数据库:', reportId);

        // 立即返回响应（不等待 PDF 生成）
        res.json({
            success: true,
            message: '测评数据已提交，报告正在生成中',
            reportId: reportId,
            assessmentId: assessment.id
        });

        // 异步生成 PDF 报告
        generatePDFReport(assessment)
            .then(async (fileName) => {
                // 更新数据库记录
                const updatedDb = readDB();
                const record = updatedDb.find(a => a.id === assessment.id);
                if (record) {
                    record.pdfGenerated = true;
                    record.pdfFileName = fileName;

                    // 发送 Webhook 通知
                    const webhookSuccess = await sendWebhookNotification(record, fileName);
                    record.webhookSent = webhookSuccess;

                    writeDB(updatedDb);
                }
            })
            .catch(error => {
                console.error('❌ PDF 生成失败:', error);
            });

    } catch (error) {
        console.error('❌ 提交测评失败:', error);
        res.status(500).json({ error: '服务器内部错误' });
    }
});

// 获取报告状态
app.get('/api/report-status/:id', (req, res) => {
    const db = readDB();
    const record = db.find(a => a.reportId === req.params.id || a.id === req.params.id);

    if (!record) {
        return res.status(404).json({ error: '未找到该测评记录' });
    }

    res.json({
        reportId: record.reportId,
        pdfGenerated: record.pdfGenerated,
        pdfFileName: record.pdfFileName,
        downloadUrl: record.pdfFileName ? `http://${SERVER_IP}:${PORT}/reports/${record.pdfFileName}` : null,
        webhookSent: record.webhookSent
    });
});

// 获取所有测评记录（管理后台用）
app.get('/api/assessments', (req, res) => {
    const db = readDB();
    // 隐藏 radarImage 以减少响应大小
    const sanitized = db.map(({ radarImage, ...rest }) => rest);
    res.json(sanitized);
});

// 启动服务器
app.listen(PORT, () => {
    console.log(`\n🚀 德湃测评后端服务已启动`);
    console.log(`   地址: http://localhost:${PORT}`);
    console.log(`   API: POST http://localhost:${PORT}/api/submit-assessment`);
    console.log(`   报告: http://localhost:${PORT}/reports/`);
    console.log(`\n📌 环境变量配置:`);
    console.log(`   WEBHOOK_URL: ${WECHAT_WEBHOOK_URL.substring(0, 50)}...`);
    console.log(`   SERVER_IP: ${SERVER_IP}\n`);
});

module.exports = app;
