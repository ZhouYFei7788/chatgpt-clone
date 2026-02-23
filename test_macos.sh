#!/bin/bash

# ChatGPT 克隆项目 macOS 测试脚本

# 设置颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_message() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}  ChatGPT 克隆项目测试${NC}"
    echo -e "${BLUE}================================${NC}"
}

# 获取项目目录
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_NAME="com.yourname.chatgpt"

print_header

# 测试系统依赖
print_message "测试系统依赖..."

# 测试 Python3
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    print_message "✅ Python3: $PYTHON_VERSION"
else
    print_error "❌ Python3 未安装"
    exit 1
fi

# 测试 Node.js
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    print_message "✅ Node.js: $NODE_VERSION"
else
    print_error "❌ Node.js 未安装"
    exit 1
fi

# 测试 Git
if command -v git &> /dev/null; then
    GIT_VERSION=$(git --version)
    print_message "✅ Git: $GIT_VERSION"
else
    print_error "❌ Git 未安装"
    exit 1
fi

# 测试项目文件
print_message "测试项目文件..."

if [ -f "$PROJECT_DIR/app.py" ]; then
    print_message "✅ 后端文件存在"
else
    print_error "❌ 后端文件不存在"
    exit 1
fi

if [ -f "$PROJECT_DIR/package.json" ]; then
    print_message "✅ 前端文件存在"
else
    print_error "❌ 前端文件不存在"
    exit 1
fi

if [ -f "$PROJECT_DIR/.env" ]; then
    print_message "✅ 环境配置文件存在"
else
    print_warning "⚠️  环境配置文件不存在，请先运行安装脚本"
fi

# 测试 Python 依赖
print_message "测试 Python 依赖..."
cd "$PROJECT_DIR"
if python3 -c "import flask, openai, flask_cors, flask_jwt_extended, flask_sqlalchemy" 2>/dev/null; then
    print_message "✅ Python 依赖正常"
else
    print_warning "⚠️  Python 依赖不完整，请运行: pip3 install -r requirements.txt"
fi

# 测试 Node.js 依赖
print_message "测试 Node.js 依赖..."
if [ -d "node_modules" ]; then
    print_message "✅ Node.js 依赖已安装"
else
    print_warning "⚠️  Node.js 依赖未安装，请运行: npm install"
fi

# 测试服务状态
print_message "测试服务状态..."
if launchctl list | grep -q "$SERVICE_NAME"; then
    print_message "✅ 启动服务已配置"
    
    # 检查服务是否运行
    if launchctl list | grep "$SERVICE_NAME" | grep -q "running"; then
        print_message "✅ 服务正在运行"
    else
        print_warning "⚠️  服务已配置但未运行"
    fi
else
    print_warning "⚠️  启动服务未配置，请运行安装脚本"
fi

# 测试端口
print_message "测试端口占用..."

# 测试后端端口
if lsof -i :5000 &> /dev/null; then
    print_message "✅ 后端端口 5000 已被占用（可能正在运行）"
else
    print_warning "⚠️  后端端口 5000 未被占用"
fi

# 测试前端端口
if lsof -i :3000 &> /dev/null; then
    print_message "✅ 前端端口 3000 已被占用（可能正在运行）"
else
    print_warning "⚠️  前端端口 3000 未被占用"
fi

# 测试网络连接
print_message "测试网络连接..."

# 测试后端连接
if curl -s http://localhost:5000/api/user &> /dev/null; then
    print_message "✅ 后端服务响应正常"
else
    print_warning "⚠️  后端服务无响应"
fi

# 测试前端连接
if curl -s http://localhost:3000 &> /dev/null; then
    print_message "✅ 前端服务响应正常"
else
    print_warning "⚠️  前端服务无响应"
fi

# 显示日志
print_message "最近的日志："
if [ -f "$HOME/Library/Logs/chatgpt-clone.log" ]; then
    echo "--- 最后 10 行日志 ---"
    tail -n 10 "$HOME/Library/Logs/chatgpt-clone.log"
else
    print_warning "⚠️  日志文件不存在"
fi

print_message ""
print_message "🎉 测试完成！"
print_message ""
print_message "如果发现问题，请："
print_message "1. 检查日志文件: tail -f $HOME/Library/Logs/chatgpt-clone.log"
print_message "2. 重启服务: launchctl stop $SERVICE_NAME && launchctl start $SERVICE_NAME"
print_message "3. 重新安装: ./uninstall_macos.sh && ./install_macos.sh"

