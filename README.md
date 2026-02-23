# ChatGPT 克隆项目

一个功能完整的 ChatGPT 克隆应用，支持用户注册、登录、对话管理、文件上传等功能。

## 功能特性

### 🔐 用户管理
- 用户注册和登录
- 密码修改
- 用户信息管理
- JWT 身份验证

### 💬 对话功能
- 与 OpenAI GPT 模型对话
- 多轮对话保存
- 对话历史管理
- 对话标题编辑
- 对话删除

### 📁 文件管理
- 文件上传（支持多种格式）
- 文件列表查看
- 文件删除
- 拖拽上传支持

### 🎨 界面设计
- 现代化的深色主题
- 响应式设计
- 流畅的动画效果
- 直观的用户界面

## 技术栈

### 后端
- **Flask** - Python Web 框架
- **SQLAlchemy** - ORM 数据库操作
- **JWT** - 身份验证
- **OpenAI API** - AI 对话服务
- **Flask-CORS** - 跨域支持

### 前端
- **React** - 用户界面框架
- **React Router** - 路由管理
- **Axios** - HTTP 客户端
- **Lucide React** - 图标库
- **React Dropzone** - 文件上传

## 安装和运行

### 方法一：macOS 自动安装（推荐）

如果您使用的是 macOS 系统，可以使用自动安装脚本：

```bash
# 克隆项目
git clone <repository-url>
cd chatgpt-clone

# 运行自动安装脚本
./install_macos.sh
```

安装脚本会自动：
- 检查并安装必要的系统依赖（Python3、Node.js、Git）
- 安装项目依赖
- 配置系统启动服务
- 启动 ChatGPT 克隆项目

### 方法二：手动安装

#### 1. 克隆项目
```bash
git clone <repository-url>
cd chatgpt-clone
```

#### 2. 安装后端依赖
```bash
pip install -r requirements.txt
```

#### 3. 安装前端依赖
```bash
npm install
```

#### 4. 配置环境变量
复制 `env.example` 文件为 `.env` 并填入相应配置：

```bash
cp env.example .env
```

编辑 `.env` 文件：
```env
SECRET_KEY=your-secret-key-here
DATABASE_URL=sqlite:///app.db
OPENAI_API_KEY=your-openai-api-key-here
REACT_APP_API_URL=http://localhost:5000/api
```

#### 5. 运行服务

**使用启动脚本（推荐）：**
```bash
# Linux/Mac
./start.sh

# Windows
start.bat

# macOS 专用（支持系统启动）
./start_macos.sh
```

**手动启动：**
```bash
# 后端服务
python app.py

# 前端服务（新终端窗口）
npm start
```

后端服务将在 `http://localhost:5000` 启动
前端应用将在 `http://localhost:3000` 启动

## 使用说明

### 1. 注册和登录
- 访问应用后，首先需要注册一个账号
- 填写用户名、邮箱和密码完成注册
- 注册成功后会自动登录

### 2. 开始对话
- 登录后可以开始与 AI 对话
- 输入消息并按回车或点击发送按钮
- 对话会自动保存到历史记录

### 3. 管理对话
- 左侧边栏显示所有对话历史
- 点击对话可以切换查看
- 可以编辑对话标题
- 可以删除不需要的对话

### 4. 文件上传
- 点击侧边栏的上传按钮
- 支持拖拽上传或点击选择文件
- 支持多种文件格式（PDF、Word、图片、文本等）
- 可以查看和管理已上传的文件

### 5. 用户设置
- 点击设置按钮查看个人信息
- 可以修改密码
- 可以退出登录

## API 接口

### 用户相关
- `POST /api/register` - 用户注册
- `POST /api/login` - 用户登录
- `GET /api/user` - 获取用户信息
- `PUT /api/user/password` - 修改密码

### 对话相关
- `GET /api/conversations` - 获取对话列表
- `POST /api/conversations` - 创建新对话
- `GET /api/conversations/{id}/messages` - 获取对话消息
- `POST /api/conversations/{id}/messages` - 发送消息
- `PUT /api/conversations/{id}` - 更新对话标题
- `DELETE /api/conversations/{id}` - 删除对话

### 文件相关
- `GET /api/files` - 获取文件列表
- `POST /api/upload` - 上传文件
- `DELETE /api/files/{id}` - 删除文件

## 项目结构

```
chatgpt-clone/
├── app.py                    # Flask 后端主文件
├── requirements.txt          # Python 依赖
├── package.json             # Node.js 依赖
├── env.example              # 环境变量示例
├── start.sh                 # Linux/Mac 启动脚本
├── start.bat                # Windows 启动脚本
├── start_macos.sh           # macOS 专用启动脚本
├── stop_macos.sh            # macOS 停止脚本
├── install_macos.sh         # macOS 自动安装脚本
├── uninstall_macos.sh       # macOS 卸载脚本
├── test_macos.sh            # macOS 测试脚本
├── com.yourname.chatgpt.plist # macOS 启动服务配置
├── public/                  # 静态文件
│   └── index.html
└── src/                     # React 前端源码
    ├── components/          # React 组件
    │   ├── Login.js
    │   ├── Register.js
    │   ├── ChatInterface.js
    │   ├── ConversationHistory.js
    │   ├── FileUpload.js
    │   └── UserSettings.js
    ├── services/            # API 服务
    │   └── api.js
    ├── utils/              # 工具函数
    │   └── auth.js
    ├── App.js              # 主应用组件
    ├── index.js            # 入口文件
    └── index.css           # 全局样式
```

## macOS 系统管理

### 服务管理命令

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

# 查看日志
tail -f ~/Library/Logs/chatgpt-clone.log

# 卸载服务
./uninstall_macos.sh
```

### 开机自启动

安装完成后，ChatGPT 克隆项目会自动配置为开机自启动。服务会在系统启动时自动运行，无需手动操作。

### 日志文件

- 主日志：`~/Library/Logs/chatgpt-clone.log`
- 错误日志：`~/Library/Logs/chatgpt-clone-error.log`

## 注意事项

1. **OpenAI API Key**: 需要有效的 OpenAI API Key 才能使用对话功能
2. **数据库**: 默认使用 SQLite，生产环境建议使用 PostgreSQL 或 MySQL
3. **文件上传**: 上传的文件存储在 `uploads` 目录中
4. **安全性**: 生产环境请修改默认的 SECRET_KEY
5. **macOS 权限**: 首次运行时可能需要授予终端访问权限

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！
