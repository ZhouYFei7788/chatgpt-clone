# macOS 使用指南

## 快速开始

### 1. 自动安装（推荐）

```bash
# 克隆项目
git clone <repository-url>
cd chatgpt-clone

# 运行自动安装脚本
./install_macos.sh
```

### 2. 配置 OpenAI API Key

编辑 `.env` 文件，填入您的 OpenAI API Key：

```bash
nano .env
```

将 `your-openai-api-key-here` 替换为您的实际 API Key。

### 3. 访问应用

安装完成后，打开浏览器访问：
- 前端：http://localhost:3000
- 后端：http://localhost:5000

## 常用命令

### 服务管理

```bash
# 查看服务状态
launchctl list | grep com.yourname.chatgpt

# 启动服务
launchctl start com.yourname.chatgpt

# 停止服务
launchctl stop com.yourname.chatgpt

# 重启服务
launchctl unload ~/Library/LaunchAgents/com.yourname.chatgpt.plist
launchctl load ~/Library/LaunchAgents/com.yourname.chatgpt.plist
```

### 日志查看

```bash
# 查看实时日志
tail -f ~/Library/Logs/chatgpt-clone.log

# 查看错误日志
tail -f ~/Library/Logs/chatgpt-clone-error.log

# 查看最近日志
tail -n 50 ~/Library/Logs/chatgpt-clone.log
```

### 测试和诊断

```bash
# 运行测试脚本
./test_macos.sh

# 检查端口占用
lsof -i :3000  # 前端端口
lsof -i :5000  # 后端端口

# 检查进程
ps aux | grep python3
ps aux | grep node
```

## 故障排除

### 1. 服务无法启动

```bash
# 检查日志
tail -f ~/Library/Logs/chatgpt-clone.log

# 手动启动测试
./start_macos.sh
```

### 2. 端口被占用

```bash
# 查找占用端口的进程
lsof -i :3000
lsof -i :5000

# 杀死占用进程
kill -9 <PID>
```

### 3. 依赖问题

```bash
# 重新安装 Python 依赖
pip3 install -r requirements.txt

# 重新安装 Node.js 依赖
npm install
```

### 4. 权限问题

```bash
# 检查脚本权限
ls -la *.sh

# 设置执行权限
chmod +x *.sh
```

## 卸载

```bash
# 完全卸载
./uninstall_macos.sh
```

## 开机自启动

安装完成后，ChatGPT 克隆项目会自动配置为开机自启动。您可以在以下位置管理：

1. **系统偏好设置** > **用户与群组** > **登录项**
2. 使用命令行：`launchctl list | grep com.yourname.chatgpt`

## 安全注意事项

1. **API Key 安全**：请妥善保管您的 OpenAI API Key，不要分享给他人
2. **网络安全**：默认配置仅允许本地访问，如需外网访问请修改防火墙设置
3. **数据备份**：定期备份 `uploads` 目录和数据库文件

## 性能优化

1. **内存使用**：如果系统内存不足，可以调整 Node.js 内存限制
2. **日志清理**：定期清理日志文件以节省磁盘空间
3. **数据库优化**：大量数据时建议使用 PostgreSQL 替代 SQLite

## 更新项目

```bash
# 拉取最新代码
git pull origin main

# 重新安装依赖
pip3 install -r requirements.txt
npm install

# 重启服务
launchctl stop com.yourname.chatgpt
launchctl start com.yourname.chatgpt
```

## 技术支持

如果遇到问题，请：

1. 查看日志文件
2. 运行测试脚本
3. 检查系统依赖
4. 查看项目 README 文档

