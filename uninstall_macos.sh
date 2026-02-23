#!/bin/bash

# ChatGPT 克隆项目 macOS 卸载脚本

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
    echo -e "${BLUE}  ChatGPT 克隆项目 macOS 卸载${NC}"
    echo -e "${BLUE}================================${NC}"
}

# 获取项目目录
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_NAME="com.yourname.chatgpt"
PLIST_FILE="$HOME/Library/LaunchAgents/${SERVICE_NAME}.plist"

print_header

# 确认卸载
echo -e "${YELLOW}您确定要卸载 ChatGPT 克隆项目吗？${NC}"
echo -e "${YELLOW}这将停止服务并删除相关文件。${NC}"
read -p "请输入 'yes' 确认卸载: " confirm

if [ "$confirm" != "yes" ]; then
    print_message "取消卸载"
    exit 0
fi

# 停止服务
print_message "停止服务..."
if launchctl list | grep -q "$SERVICE_NAME"; then
    launchctl stop "$SERVICE_NAME"
    sleep 2
    print_message "✅ 服务已停止"
else
    print_message "ℹ️  服务未运行"
fi

# 卸载服务
print_message "卸载启动服务..."
if [ -f "$PLIST_FILE" ]; then
    launchctl unload "$PLIST_FILE"
    rm "$PLIST_FILE"
    print_message "✅ 启动服务已卸载"
else
    print_message "ℹ️  启动服务文件不存在"
fi

# 停止所有相关进程
print_message "停止相关进程..."
pkill -f "python3 app.py" 2>/dev/null
pkill -f "npm start" 2>/dev/null
pkill -f "start_macos.sh" 2>/dev/null

# 清理进程ID文件
if [ -f "$PROJECT_DIR/.backend_pid" ]; then
    rm "$PROJECT_DIR/.backend_pid"
fi
if [ -f "$PROJECT_DIR/.frontend_pid" ]; then
    rm "$PROJECT_DIR/.frontend_pid"
fi

print_message "✅ 相关进程已停止"

# 询问是否删除项目文件
echo -e "${YELLOW}是否删除项目文件？${NC}"
echo -e "${YELLOW}这将删除整个项目目录: $PROJECT_DIR${NC}"
read -p "请输入 'yes' 确认删除项目文件: " delete_files

if [ "$delete_files" = "yes" ]; then
    print_message "删除项目文件..."
    cd "$HOME"
    rm -rf "$PROJECT_DIR"
    print_message "✅ 项目文件已删除"
else
    print_message "ℹ️  保留项目文件"
fi

# 询问是否删除日志文件
echo -e "${YELLOW}是否删除日志文件？${NC}"
read -p "请输入 'yes' 确认删除日志文件: " delete_logs

if [ "$delete_logs" = "yes" ]; then
    print_message "删除日志文件..."
    rm -f "$HOME/Library/Logs/chatgpt-clone.log"
    rm -f "$HOME/Library/Logs/chatgpt-clone-error.log"
    print_message "✅ 日志文件已删除"
else
    print_message "ℹ️  保留日志文件"
fi

# 询问是否删除依赖
echo -e "${YELLOW}是否删除 Python 和 Node.js 依赖？${NC}"
echo -e "${YELLOW}注意：这可能会影响其他项目${NC}"
read -p "请输入 'yes' 确认删除依赖: " delete_deps

if [ "$delete_deps" = "yes" ]; then
    print_message "删除依赖..."
    
    # 删除 Python 依赖
    if [ -d "$PROJECT_DIR" ]; then
        cd "$PROJECT_DIR"
        pip3 uninstall -r requirements.txt -y 2>/dev/null
    fi
    
    # 删除 Node.js 依赖
    if [ -d "$PROJECT_DIR" ]; then
        rm -rf "$PROJECT_DIR/node_modules"
    fi
    
    print_message "✅ 依赖已删除"
else
    print_message "ℹ️  保留依赖"
fi

print_message ""
print_message "🎉 卸载完成！"
print_message ""
print_message "如果将来需要重新安装，请运行："
print_message "  ./install_macos.sh"

