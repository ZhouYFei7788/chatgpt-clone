#!/bin/bash

# ChatGPT 克隆项目启动脚本

echo "🚀 启动 ChatGPT 克隆项目..."

# 检查是否存在 .env 文件
if [ ! -f .env ]; then
    echo "⚠️  未找到 .env 文件，正在从 env.example 创建..."
    cp env.example .env
    echo "📝 请编辑 .env 文件并填入您的 OpenAI API Key"
    echo "   编辑完成后重新运行此脚本"
    exit 1
fi

# 检查 Python 依赖
echo "🔍 检查 Python 依赖..."
# 优先使用项目本地虚拟环境
if [ -d ".venv" ]; then
    # shellcheck disable=SC1091
    source .venv/bin/activate 2>/dev/null || true
fi

PYTHON_BIN="python3"
PIP_BIN="pip3"

if ! command -v $PYTHON_BIN >/dev/null 2>&1; then
    PYTHON_BIN="python"
fi
if ! command -v $PIP_BIN >/dev/null 2>&1; then
    PIP_BIN="pip"
fi

if ! $PYTHON_BIN -c "import flask, flask_jwt_extended" 2>/dev/null; then
    echo "📦 安装 Python 依赖..."
    $PIP_BIN install -r requirements.txt || exit 1
fi

# 检查 Node.js 依赖
echo "🔍 检查 Node.js 依赖..."
if [ ! -d "node_modules" ]; then
    echo "📦 安装 Node.js 依赖..."
    npm install
fi

# 创建上传目录
mkdir -p uploads
mkdir -p logs

# 开启 Flask 调试与无缓冲输出，便于日志实时打印
export FLASK_ENV=development
export FLASK_DEBUG=1
export PYTHONUNBUFFERED=1

echo "🎯 启动后端服务... (日志: logs/backend.log)"
$PYTHON_BIN app.py >> logs/backend.log 2>&1 &
BACKEND_PID=$!

# 等待后端启动
sleep 3

echo "🎯 启动前端服务... (日志: logs/frontend.log)"
npm start >> logs/frontend.log 2>&1 &
FRONTEND_PID=$!

echo "✅ 服务启动完成！"
echo "🌐 前端地址: http://localhost:3000"
echo "🔧 后端地址: http://localhost:5000"
echo ""
echo "按 Ctrl+C 停止所有服务"

echo "— 日志查看建议 —"
echo " 后端日志: tail -f logs/backend.log"
echo " 前端日志: tail -f logs/frontend.log"

# 等待用户中断
trap "echo '🛑 正在停止服务...'; kill $BACKEND_PID $FRONTEND_PID; exit" INT
wait
