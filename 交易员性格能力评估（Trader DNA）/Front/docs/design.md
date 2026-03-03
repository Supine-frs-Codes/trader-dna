# 视觉设计规范 (Design.md V2.0)

1. ## 品牌视觉定位 (Brand Positioning)

- 核心关键词：透明 (Transparency)、效率 (Efficiency)、系统化 (Systematic)、现代机构 (Modern Institutional)。
- 设计理念：采用“白/灰底+机构红点缀”的配色方案，模仿彭博终端（Bloomberg）的专业报表与现代交易平台（如 FTMO, Topstep）的界面语言，强调数据的清晰度与执行的果断性。

2. ## 色彩系统 (Standard Colors)

根据提供的代码，德湃的品牌基准色定义如下：

|**变量**|**颜色 (HEX)**|**用途**||||
| --| ------| ------------------------------------------------------| --| --| --|
|**Primary**|​`#D32F2F`|核心行动按钮 (CTA)、Logo、订单流失衡信号、重点强调。||||
|**Primary Hover**|​`#B71C1C`|悬停状态反馈。||||
|**Background**|​`#FFFFFF`|全局背景，确保数据阅读的纯净度。||||
|**Slate-900**|​`#0F172A`|标题文字，极致的专业沉稳感。||||
|**Slate-600**|​`#475569`|正文说明文字。||||
|**Border/Divider**|​`#F1F5F9`|模块分割，低调的秩序感。||||

3. ## 字体与排版规范 (Typography)

- 英文字体：Inter (Google Fonts) —— 极简的现代无衬线体，适合金融数字显示。
- 中文字体：Noto Sans SC (思源黑体) —— 保证国内用户在各终端的一致性体验。
- 标题规范：使用 font-bold 与 tracking-tight，增强视觉冲击力。
- 数字显示：在涉及订单流数据（成交量、价格）时，优先保持 tabular-nums (等宽数字) 属性，确保数据对齐。

4. ## 核心交互组件 (Component Standards)

### 4.1 磨砂玻璃与粒子背景 (Hybrid Visual)

- 底层层级：保留粒子连线动画（Canvas），但颜色调整为 rgba(211, 47, 47, 0.05)，仅作为隐约的背景纹理，不干扰阅读。
- 卡片设计：

### 4.2 动效定义 (Animations)

- 淡入上移 (Fade-In-Up)：用于页面滚动加载，增强节奏感。
- 无限滚动横轴 (Scroll-X)：用于展示合作伙伴（辉立、EBC、Bybit）或实时盈利喜报。
- 悬停缩放 (Hover-Scale)：所有的交易策略卡片、考试盘选项在鼠标悬停时均需有 scale(1.05) 的平滑缩放。

5. ## 核心页面布局规范
6. 导航栏 (Header)：高度固定，半透明背景，带有一像素的底部边框。
7. 英雄区 (Hero Section)：左侧为强力的文案引导（德湃金/红），右侧为抽象的订单流数据模型或 ATAS 软件 UI 样片。
8. 信任遮罩 (Mask Fade Edges)：在展示轮播图或数据流时，两侧需带有 linear-gradient 的淡入淡出遮罩，营造视觉的延伸感。
9. ## 开发者执行建议 (Implementation)

- 响应式优先：由于交易员经常在手机上查看行情或测评，所有页面必须严格遵循 Tailwind 的 sm/md/lg/xl 断点。
- 暗黑模式 (Dark Mode)：虽然当前页面以白色为主，但必须支持通过 dark: 前缀切换至“赛博黑金”模式，以适应交易员夜间复盘的需求。
- ‍

  - ​**框架**：React 19 + Tailwind CSS。
  - ​**动效库**：Framer Motion。
  - ​**图标库**：Font Awesome 6.4.0。

既然我们已经确定了基于 Tailwind CSS、Framer Motion 和 Lenis 的现代机构视觉风格（Design.md V2.0），我为你准备了这段针对“测评结果页”的核心动效代码。

这段代码模拟了职业交易终端的“诊断扫描”过程：文字会像打字机一样流式弹出，数值会从0开始滚动，且带有平滑的入场动画。

### 德湃测评结果页：流式诊断动效样例

你可以将这段代码集成到你的 React/Vite 项目中，或者作为前端开发的逻辑参考：

```Plain
import React, { useEffect, useState } from 'react';
import { motion, useSpring, useTransform } from 'framer-motion';

// 模拟诊断报告数据
const DIAGNOSIS_DATA = {
  type: "冷酷猎手 (The Cold Hunter)",
  score: 92,
  analysis: [
    "正在检索 L2 订单流博弈数据...",
    "心理防线强度：极高。检测到在极端波动下心率维持稳定。",
    "执行偏差率：< 0.3%。具备极强的指令遵守能力。",
    "逻辑深度：深度理解机构流动性收割原理。",
    "诊断建议：推荐进入 ATAS 考试盘实战，建议配置纳指 NQ 交易策略。"
  ]
};

const ResultPage = () => {
  const [displayText, setDisplayText] = useState([]);
  const [isComplete, setIsComplete] = useState(false);

  // 数值滚动动画逻辑 (0 -> 92)
  const springScore = useSpring(0, { stiffness: 20, damping: 10 });
  const displayScore = useTransform(springScore, (current) => Math.floor(current));

  useEffect(() => {
    // 启动分数滚动
    springScore.set(DIAGNOSIS_DATA.score);

    // 模拟逐行流式输出诊断文字
    let i = 0;
    const interval = setInterval(() => {
      if (i < DIAGNOSIS_DATA.analysis.length) {
        setDisplayText(prev => [...prev, DIAGNOSIS_DATA.analysis[i]]);
        i++;
      } else {
        setIsComplete(true);
        clearInterval(interval);
      }
    }, 800); // 每800ms弹出一行

    return () => clearInterval(interval);
  }, [springScore]);

  return (
    <div className="min-h-screen bg-white p-8 font-sans antialiased text-slate-600">
      <div className="max-w-2xl mx-auto mt-12">
        {/* 顶部标题动画 */}
        <motion.div 
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          className="border-b border-slate-100 pb-6 mb-8"
        >
          <span className="text-primary font-bold tracking-widest text-sm">TRADER DNA REPORT</span>
          <h1 className="text-4xl font-bold text-slate-900 mt-2">{DIAGNOSIS_DATA.type}</h1>
        </motion.div>

        {/* 分数展示区 */}
        <div className="flex items-baseline gap-4 mb-12">
          <motion.span className="text-7xl font-bold text-primary italic">
            {displayScore}
          </motion.span>
          <span className="text-slate-400 font-medium">/ 100 综合适格分</span>
        </div>

        {/* 流式诊断文字区 */}
        <div className="space-y-4 mb-12 min-h-[300px]">
          {displayText.map((line, index) => (
            <motion.div
              key={index}
              initial={{ opacity: 0, x: -10 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ duration: 0.5 }}
              className="flex items-start gap-3"
            >
              <span className="text-primary mt-1">▶</span>
              <p className="text-lg leading-relaxed text-slate-700 font-medium">
                {line}
              </p>
            </motion.div>
          ))}
        </div>

        {/* 底部引导动作 - 仅在文字显示完成后弹出 */}
        {isComplete && (
          <motion.div
            initial={{ opacity: 0, scale: 0.95 }}
            animate={{ opacity: 1, scale: 1 }}
            className="bg-slate-50 p-6 rounded-lg border border-slate-100 text-center"
          >
            <p className="text-sm text-slate-500 mb-4">报告已加密存储，请添加助理 Sera 领取完整 PDF 版职业生涯规划</p>
            <button className="bg-primary hover:bg-primary-hover text-white px-8 py-3 rounded-md font-bold transition-all shadow-lg shadow-primary/20">
              立即对接职业顾问
            </button>
          </motion.div>
        )}
      </div>
    </div>
  );
};

export default ResultPage;
```
