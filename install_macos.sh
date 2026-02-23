#!/bin/bash

# ChatGPT 克隆项目 macOS 安装脚本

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
    echo -e "${BLUE}  ChatGPT 克隆项目 macOS 安装${NC}"
    echo -e "${BLUE}================================${NC}"
}

# 获取项目目录
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_NAME="com.yourname.chatgpt"
PLIST_FILE="$HOME/Library/LaunchAgents/${SERVICE_NAME}.plist"

print_header

# 检查是否为管理员权限
if [[ $EUID -eq 0 ]]; then
    print_error "请不要使用管理员权限运行此脚本"
    exit 1
fi

# 检查 macOS 版本
MACOS_VERSION=$(sw_vers -productVersion)
print_message "检测到 macOS 版本: $MACOS_VERSION"

# 检查必要的工具
print_message "检查系统依赖..."

# 检查 Homebrew
if ! command -v brew &> /dev/null; then
    print_warning "未检测到 Homebrew，正在安装..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [ $? -ne 0 ]; then
        print_error "Homebrew 安装失败"
        exit 1
    fi
    # 添加 Homebrew 到 PATH
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# 检查 Python3
if ! command -v python3 &> /dev/null; then
    print_warning "未检测到 Python3，正在安装..."
    brew install python3
    if [ $? -ne 0 ]; then
        print_error "Python3 安装失败"
        exit 1
    fi
fi

# 检查 Node.js
if ! command -v node &> /dev/null; then
    print_warning "未检测到 Node.js，正在安装..."
    brew install node
    if [ $? -ne 0 ]; then
        print_error "Node.js 安装失败"
        exit 1
    fi
fi

# 检查 Git
if ! command -v git &> /dev/null; then
    print_warning "未检测到 Git，正在安装..."
    brew install git
    if [ $? -ne 0 ]; then
        print_error "Git 安装失败"
        exit 1
    fi
fi

print_message "系统依赖检查完成"

# 设置脚本权限
print_message "设置脚本权限..."
chmod +x "$PROJECT_DIR/start_macos.sh"
chmod +x "$PROJECT_DIR/stop_macos.sh"
chmod +x "$PROJECT_DIR/install_macos.sh"

# 创建必要的目录
print_message "创建必要的目录..."
mkdir -p "$HOME/Library/Logs"
mkdir -p "$HOME/Library/LaunchAgents"
mkdir -p "$PROJECT_DIR/uploads"

# 检查 .env 文件
if [ ! -f "$PROJECT_DIR/.env" ]; then
    print_warning "未找到 .env 文件，正在创建..."
    cp "$PROJECT_DIR/env.example" "$PROJECT_DIR/.env"
    print_warning "请编辑 $PROJECT_DIR/.env 文件并填入您的 OpenAI API Key"
    print_warning "编辑完成后重新运行此脚本"
    exit 1
fi

# 安装 Python 依赖
print_message "安装 Python 依赖..."
cd "$PROJECT_DIR"
pip3 install -r requirements.txt
if [ $? -ne 0 ]; then
    print_error "Python 依赖安装失败"
    exit 1
fi

# 安装 Node.js 依赖
print_message "安装 Node.js 依赖..."
npm install
if [ $? -ne 0 ]; then
    print_error "Node.js 依赖安装失败"
    exit 1
fi

# 更新 plist 文件中的路径
print_message "配置启动服务..."
sed "s|/Users/yfei|$HOME|g" "$PROJECT_DIR/com.yourname.chatgpt.plist" > "$PLIST_FILE"

# 加载服务
print_message "加载启动服务..."
launchctl load "$PLIST_FILE"

if [ $? -eq 0 ]; then
    print_message "✅ 服务加载成功"
else
    print_error "❌ 服务加载失败"
    exit 1
fi

# 启动服务
print_message "启动 ChatGPT 克隆项目..."
launchctl start "$SERVICE_NAME"

if [ $? -eq 0 ]; then
    print_message "✅ 服务启动成功"
else
    print_error "❌ 服务启动失败"
    exit 1
fi

# 显示状态
print_message "检查服务状态..."
sleep 3

if launchctl list | grep -q "$SERVICE_NAME"; then
    print_message "✅ 服务正在运行"
    print_message "🌐 前端地址: http://localhost:3000"
    print_message "🔧 后端地址: http://localhost:5000"
    print_message "📝 日志文件: $HOME/Library/Logs/chatgpt-clone.log"
else
    print_error "❌ 服务未运行，请检查日志文件"
    print_error "日志文件位置: $HOME/Library/Logs/chatgpt-clone.log"
fi

print_message ""
print_message "🎉 安装完成！"
print_message ""
print_message "管理命令："
print_message "  启动服务: launchctl start $SERVICE_NAME"
print_message "  停止服务: launchctl stop $SERVICE_NAME"
print_message "  重启服务: launchctl unload $PLIST_FILE && launchctl load $PLIST_FILE"
print_message "  查看状态: launchctl list | grep $SERVICE_NAME"
print_message "  查看日志: tail -f $HOME/Library/Logs/chatgpt-clone.log"
print_message ""
print_message "卸载命令："
print_message "  launchctl unload $PLIST_FILE"
print_message "  rm $PLIST_FILE"

