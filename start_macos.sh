#!/bin/bash

# ChatGPT 克隆项目 macOS 启动脚本
# 用于系统启动时自动运行

# 设置工作目录为脚本所在目录
cd "$(dirname "$0")"

# 设置环境变量
export PATH="/usr/local/bin:/usr/bin:/bin:$PATH"

# 日志文件
LOG_FILE="$HOME/Library/Logs/chatgpt-clone.log"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# 检查并创建必要的目录
mkdir -p "$HOME/Library/Logs"
mkdir -p uploads

log "🚀 启动 ChatGPT 克隆项目..."

# 检查是否存在 .env 文件
if [ ! -f .env ]; then
    log "⚠️  未找到 .env 文件，正在从 env.example 创建..."
    cp env.example .env
    log "📝 请编辑 .env 文件并填入您的 OpenAI API Key"
    log "   编辑完成后重新运行此脚本"
    exit 1
fi

# 检查 Python 是否安装
if ! command -v python3 &> /dev/null; then
    log "❌ Python3 未安装，请先安装 Python3"
    exit 1
fi

# 检查 Node.js 是否安装
if ! command -v node &> /dev/null; then
    log "❌ Node.js 未安装，请先安装 Node.js"
    exit 1
fi

# 检查 Python 依赖
log "🔍 检查 Python 依赖..."
if ! python3 -c "import flask" 2>/dev/null; then
    log "📦 安装 Python 依赖..."
    pip3 install -r requirements.txt >> "$LOG_FILE" 2>&1
    if [ $? -ne 0 ]; then
        log "❌ Python 依赖安装失败"
        exit 1
    fi
fi

# 检查 Node.js 依赖
log "🔍 检查 Node.js 依赖..."
if [ ! -d "node_modules" ]; then
    log "📦 安装 Node.js 依赖..."
    npm install >> "$LOG_FILE" 2>&1
    if [ $? -ne 0 ]; then
        log "❌ Node.js 依赖安装失败"
        exit 1
    fi
fi

# 启动后端服务
log "🎯 启动后端服务..."
python3 app.py >> "$LOG_FILE" 2>&1 &
BACKEND_PID=$!

# 等待后端启动
sleep 5

# 检查后端是否启动成功
if ! kill -0 $BACKEND_PID 2>/dev/null; then
    log "❌ 后端服务启动失败"
    exit 1
fi

log "✅ 后端服务启动成功 (PID: $BACKEND_PID)"

# 启动前端服务
log "🎯 启动前端服务..."
npm start >> "$LOG_FILE" 2>&1 &
FRONTEND_PID=$!

# 等待前端启动
sleep 10

# 检查前端是否启动成功
if ! kill -0 $FRONTEND_PID 2>/dev/null; then
    log "❌ 前端服务启动失败"
    kill $BACKEND_PID 2>/dev/null
    exit 1
fi

log "✅ 前端服务启动成功 (PID: $FRONTEND_PID)"
log "🌐 前端地址: http://localhost:3000"
log "🔧 后端地址: http://localhost:5000"

# 保存进程ID到文件，方便后续管理
echo $BACKEND_PID > .backend_pid
echo $FRONTEND_PID > .frontend_pid

log "✅ ChatGPT 克隆项目启动完成！"

# 保持脚本运行，监控服务状态
while true; do
    sleep 30
    
    # 检查后端服务状态
    if ! kill -0 $BACKEND_PID 2>/dev/null; then
        log "❌ 后端服务意外停止，尝试重启..."
        python3 app.py >> "$LOG_FILE" 2>&1 &
        BACKEND_PID=$!
        echo $BACKEND_PID > .backend_pid
        sleep 5
    fi
    
    # 检查前端服务状态
    if ! kill -0 $FRONTEND_PID 2>/dev/null; then
        log "❌ 前端服务意外停止，尝试重启..."
        npm start >> "$LOG_FILE" 2>&1 &
        FRONTEND_PID=$!
        echo $FRONTEND_PID > .frontend_pid
        sleep 10
    fi
done
