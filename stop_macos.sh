#!/bin/bash

# ChatGPT 克隆项目 macOS 停止脚本

# 设置工作目录为脚本所在目录
cd "$(dirname "$0")"

# 日志文件
LOG_FILE="$HOME/Library/Logs/chatgpt-clone.log"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

log "🛑 正在停止 ChatGPT 克隆项目..."

# 读取进程ID
if [ -f .backend_pid ]; then
    BACKEND_PID=$(cat .backend_pid)
    if kill -0 $BACKEND_PID 2>/dev/null; then
        log "🛑 停止后端服务 (PID: $BACKEND_PID)..."
        kill $BACKEND_PID
        sleep 2
        if kill -0 $BACKEND_PID 2>/dev/null; then
            log "⚠️  强制停止后端服务..."
            kill -9 $BACKEND_PID
        fi
        log "✅ 后端服务已停止"
    else
        log "ℹ️  后端服务未运行"
    fi
    rm -f .backend_pid
else
    log "ℹ️  未找到后端进程ID文件"
fi

if [ -f .frontend_pid ]; then
    FRONTEND_PID=$(cat .frontend_pid)
    if kill -0 $FRONTEND_PID 2>/dev/null; then
        log "🛑 停止前端服务 (PID: $FRONTEND_PID)..."
        kill $FRONTEND_PID
        sleep 2
        if kill -0 $FRONTEND_PID 2>/dev/null; then
            log "⚠️  强制停止前端服务..."
            kill -9 $FRONTEND_PID
        fi
        log "✅ 前端服务已停止"
    else
        log "ℹ️  前端服务未运行"
    fi
    rm -f .frontend_pid
else
    log "ℹ️  未找到前端进程ID文件"
fi

# 清理可能残留的进程
pkill -f "python3 app.py" 2>/dev/null
pkill -f "npm start" 2>/dev/null

log "✅ ChatGPT 克隆项目已完全停止"
