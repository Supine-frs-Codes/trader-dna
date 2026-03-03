/**
 * Frontend Edge Function
 * 提供前端页面访问
 */

import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

// 前端文件内容（内嵌）
const PERSONAL_INFO_HTML = `<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人信息 - 交易员DNA评估</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Microsoft YaHei', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        .container {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            padding: 40px;
            max-width: 500px;
            width: 100%;
        }
        h1 {
            color: #333;
            text-align: center;
            margin-bottom: 10px;
            font-size: 28px;
        }
        .subtitle {
            text-align: center;
            color: #666;
            margin-bottom: 30px;
            font-size: 14px;
        }
        .form-group {
            margin-bottom: 25px;
        }
        label {
            display: block;
            color: #333;
            font-weight: 500;
            margin-bottom: 8px;
            font-size: 14px;
        }
        input {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            font-size: 16px;
            transition: all 0.3s;
        }
        input:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }
        .btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102, 126, 234, 0.3);
        }
        .btn:active {
            transform: translateY(0);
        }
        .error {
            color: #e74c3c;
            font-size: 14px;
            margin-top: 5px;
            display: none;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>交易员 DNA 评估</h1>
        <p class="subtitle">请先填写您的基本信息</p>
        
        <form id="personalInfoForm">
            <div class="form-group">
                <label for="name">姓名 *</label>
                <input type="text" id="name" name="name" required placeholder="请输入您的姓名">
                <div class="error" id="nameError">请输入姓名</div>
            </div>
            
            <div class="form-group">
                <label for="wechat">微信号 *</label>
                <input type="text" id="wechat" name="wechat" required placeholder="请输入您的微信号">
                <div class="error" id="wechatError">请输入微信号</div>
            </div>
            
            <button type="submit" class="btn">开始评估</button>
        </form>
    </div>

    <script>
        document.getElementById('personalInfoForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const name = document.getElementById('name').value.trim();
            const wechat = document.getElementById('wechat').value.trim();
            
            // 验证
            let hasError = false;
            
            if (!name) {
                document.getElementById('nameError').style.display = 'block';
                hasError = true;
            } else {
                document.getElementById('nameError').style.display = 'none';
            }
            
            if (!wechat) {
                document.getElementById('wechatError').style.display = 'block';
                hasError = true;
            } else {
                document.getElementById('wechatError').style.display = 'none';
            }
            
            if (hasError) return;
            
            // 保存到 localStorage
            localStorage.setItem('userName', name);
            localStorage.setItem('userWechat', wechat);
            
            // 跳转到评估页面
            window.location.href = '/functions/v1/frontend?page=assessment';
        });
    </script>
</body>
</html>`;

const ASSESSMENT_HTML = `<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>评估问卷 - 交易员DNA评估</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Microsoft YaHei', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        h1 {
            text-align: center;
            color: #333;
            margin-bottom: 30px;
        }
        .info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 30px;
            text-align: center;
        }
        .question {
            margin-bottom: 30px;
            padding: 20px;
            background: #f8f9fa;
            border-radius: 8px;
        }
        .question-text {
            font-size: 16px;
            color: #333;
            margin-bottom: 15px;
            font-weight: 500;
        }
        .options {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .option {
            padding: 12px 15px;
            background: white;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
        }
        .option:hover {
            border-color: #667eea;
            background: #f0f4ff;
        }
        .option.selected {
            border-color: #667eea;
            background: #667eea;
            color: white;
        }
        .btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            margin-top: 20px;
        }
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102, 126, 234, 0.3);
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>交易员 DNA 评估问卷</h1>
        <div class="info">
            <p>姓名：<span id="displayName"></span> | 微信号：<span id="displayWechat"></span></p>
        </div>
        
        <div id="questions"></div>
        
        <button class="btn" onclick="submitAssessment()">提交评估</button>
    </div>

    <script>
        // 显示用户信息
        document.getElementById('displayName').textContent = localStorage.getItem('userName') || '未知';
        document.getElementById('displayWechat').textContent = localStorage.getItem('userWechat') || '未知';
        
        // 简化的问卷（实际应该从 questions.json 加载）
        const questions = [
            { id: 1, text: '您如何看待交易中的风险？', options: ['非常保守', '比较保守', '中等', '比较激进', '非常激进'], dimension: 'R' },
            { id: 2, text: '您的执行力如何？', options: ['很差', '较差', '一般', '较好', '很好'], dimension: 'E' },
            { id: 3, text: '您的逻辑思维能力如何？', options: ['很弱', '较弱', '一般', '较强', '很强'], dimension: 'L' },
            { id: 4, text: '您的专注力如何？', options: ['很差', '较差', '一般', '较好', '很好'], dimension: 'F' },
            { id: 5, text: '您的心态韧性如何？', options: ['很差', '较差', '一般', '较好', '很好'], dimension: 'A' }
        ];
        
        const answers = {};
        
        // 渲染问题
        const questionsDiv = document.getElementById('questions');
        questions.forEach(q => {
            const questionDiv = document.createElement('div');
            questionDiv.className = 'question';
            questionDiv.innerHTML = \`
                <div class="question-text">\${q.id}. \${q.text}</div>
                <div class="options" id="options-\${q.id}">
                    \${q.options.map((opt, idx) => \`
                        <div class="option" onclick="selectOption(\${q.id}, \${idx}, '\${q.dimension}')">
                            \${opt}
                        </div>
                    \`).join('')}
                </div>
            \`;
            questionsDiv.appendChild(questionDiv);
        });
        
        function selectOption(questionId, optionIndex, dimension) {
            // 清除同一问题的其他选项
            const options = document.querySelectorAll(\`#options-\${questionId} .option\`);
            options.forEach(opt => opt.classList.remove('selected'));
            options[optionIndex].classList.add('selected');
            
            // 保存答案（简化的评分：0-100）
            answers[dimension] = (optionIndex + 1) * 20;
        }
        
        async function submitAssessment() {
            // 验证是否所有问题都已回答
            if (Object.keys(answers).length < questions.length) {
                alert('请回答所有问题');
                return;
            }
            
            // 计算画像
            const persona = calculatePersona(answers);
            
            // 提交到后端
            const data = {
                name: localStorage.getItem('userName'),
                wechat: localStorage.getItem('userWechat'),
                scores: answers,
                persona: persona
            };
            
            try {
                const response = await fetch('https://demncbnvfuwibhhnzehz.supabase.co/functions/v1/submit-assessment', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });
                
                const result = await response.json();
                
                if (result.success) {
                    // 保存结果并跳转
                    localStorage.setItem('assessmentResult', JSON.stringify({ ...data, reportId: result.reportId }));
                    window.location.href = '/functions/v1/frontend?page=result';
                } else {
                    alert('提交失败：' + result.message);
                }
            } catch (error) {
                alert('提交失败：' + error.message);
            }
        }
        
        function calculatePersona(scores) {
            if (scores.E >= 80 && scores.R >= 70) return '无情交易机器';
            if (scores.L >= 80 && scores.E < 30) return '交易理论大师';
            if (scores.E < 0 || scores.R < 30) return '多巴胺枪手';
            if (scores.F >= 85 && scores.L >= 70) return '无效努力老黄牛';
            return '交易小白·潜力股';
        }
    </script>
</body>
</html>`;

const RESULT_HTML = `<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>评估结果 - 交易员DNA评估</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Microsoft YaHei', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        h1 {
            text-align: center;
            color: #333;
            margin-bottom: 30px;
        }
        .result-box {
            background: linear-gradient(135deg, #ffd89b 0%, #19547b 100%);
            padding: 30px;
            border-radius: 15px;
            text-align: center;
            margin-bottom: 30px;
        }
        .persona {
            font-size: 32px;
            font-weight: bold;
            color: white;
            margin-bottom: 10px;
        }
        .report-id {
            color: rgba(255,255,255,0.9);
            font-size: 14px;
        }
        .scores {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 15px;
            margin-bottom: 30px;
        }
        .score-card {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 10px;
            text-align: center;
        }
        .score-label {
            font-size: 12px;
            color: #666;
            margin-bottom: 10px;
        }
        .score-value {
            font-size: 32px;
            font-weight: bold;
            color: #667eea;
        }
        .message {
            background: #f0f4ff;
            padding: 20px;
            border-radius: 10px;
            border-left: 4px solid #667eea;
            margin-bottom: 20px;
        }
        .btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>评估结果</h1>
        
        <div class="result-box">
            <div class="persona" id="persona"></div>
            <div class="report-id" id="reportId"></div>
        </div>
        
        <div class="scores" id="scores"></div>
        
        <div class="message">
            <h3>✅ 评估完成</h3>
            <p>您的评估报告已生成，PDF 报告将通过企业微信发送给您。</p>
            <p>感谢您的参与！</p>
        </div>
        
        <button class="btn" onclick="window.location.href='/functions/v1/frontend'">重新评估</button>
    </div>

    <script>
        const result = JSON.parse(localStorage.getItem('assessmentResult') || '{}');
        
        if (result.persona) {
            document.getElementById('persona').textContent = result.persona;
            document.getElementById('reportId').textContent = '报告编号：' + (result.reportId || '生成中...');
            
            const scoresDiv = document.getElementById('scores');
            const dimensions = { R: '风险耐受', E: '执行力', L: '逻辑深度', F: '专注力', A: '心态韧性' };
            
            Object.entries(result.scores).forEach(([key, value]) => {
                scoresDiv.innerHTML += \`
                    <div class="score-card">
                        <div class="score-label">\${dimensions[key]}</div>
                        <div class="score-value">\${value}</div>
                    </div>
                \`;
            });
        } else {
            window.location.href = '/functions/v1/frontend';
        }
    </script>
</body>
</html>`;

// CORS 头配置
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

serve(async (req: Request): Promise<Response> => {
  // 处理 CORS 预检请求
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const url = new URL(req.url);
  const page = url.searchParams.get("page") || "personal-info";

  let html = "";
  switch (page) {
    case "assessment":
      html = ASSESSMENT_HTML;
      break;
    case "result":
      html = RESULT_HTML;
      break;
    default:
      html = PERSONAL_INFO_HTML;
  }

  // 创建响应头
  const headers = new Headers();
  headers.set("Content-Type", "text/html; charset=utf-8");
  headers.set("Access-Control-Allow-Origin", "*");
  headers.set("Access-Control-Allow-Headers", "authorization, x-client-info, apikey, content-type");
  headers.set("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  headers.set("Cache-Control", "no-cache, no-store, must-revalidate");
  headers.set("X-Content-Type-Options", "nosniff");

  return new Response(html, {
    headers: headers,
    status: 200,
  });
});
