@echo off
chcp 65001 >nul

echo 🚀 启动 ChatGPT 克隆项目...

REM 检查是否存在 .env 文件
if not exist .env (
    echo ⚠️  未找到 .env 文件，正在从 env.example 创建...
    copy env.example .env
    echo 📝 请编辑 .env 文件并填入您的 OpenAI API Key
    echo    编辑完成后重新运行此脚本
    pause
    exit /b 1
)

REM 检查 Python 依赖
echo 🔍 检查 Python 依赖...
python -c "import flask" >nul 2>&1
if errorlevel 1 (
    echo 📦 安装 Python 依赖...
    pip install -r requirements.txt
)

REM 检查 Node.js 依赖
echo 🔍 检查 Node.js 依赖...
if not exist node_modules (
    echo 📦 安装 Node.js 依赖...
    npm install
)

REM 创建上传目录
if not exist uploads mkdir uploads

echo 🎯 启动后端服务...
start /b python app.py

REM 等待后端启动
timeout /t 3 /nobreak >nul

echo 🎯 启动前端服务...
start /b npm start

echo ✅ 服务启动完成！
echo 🌐 前端地址: http://localhost:3000
echo 🔧 后端地址: http://localhost:5000
echo.
echo 按任意键停止所有服务
pause >nul

