from flask import Flask, request, jsonify
from flask_cors import CORS
from flask_jwt_extended import JWTManager, create_access_token, jwt_required, get_jwt_identity
from flask_sqlalchemy import SQLAlchemy
from werkzeug.security import generate_password_hash, check_password_hash
from werkzeug.utils import secure_filename
import os
import openai
from datetime import datetime, timedelta
import bcrypt
import json
from dotenv import load_dotenv
import logging
from logging.handlers import RotatingFileHandler
from flask import g
import time

# 加载环境变量
load_dotenv()

app = Flask(__name__)
app.config['SECRET_KEY'] = os.getenv('SECRET_KEY', 'dev-secret-key')
app.config['SQLALCHEMY_DATABASE_URI'] = os.getenv('DATABASE_URL', 'sqlite:///app.db')
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
app.config['JWT_SECRET_KEY'] = os.getenv('SECRET_KEY', 'dev-secret-key')
app.config['JWT_ACCESS_TOKEN_EXPIRES'] = timedelta(hours=24)

# 初始化扩展
db = SQLAlchemy(app)
jwt = JWTManager(app)
# 显式开启 CORS，允许前端开发端口访问，支持预检与带凭据
CORS(
    app,
    resources={r"/api/*": {
        "origins": [
            "http://localhost:3000",
            "http://127.0.0.1:3000"
        ],
        "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
        "allow_headers": ["Content-Type", "Authorization"],
        "supports_credentials": True
    }}
)

# 日志配置（写入 logs/app.log）
os.makedirs('logs', exist_ok=True)
log_handler = RotatingFileHandler('logs/app.log', maxBytes=5 * 1024 * 1024, backupCount=2, encoding='utf-8')
log_formatter = logging.Formatter('[%(asctime)s] %(levelname)s in %(module)s: %(message)s')
log_handler.setFormatter(log_formatter)
log_handler.setLevel(logging.INFO)
if not app.logger.handlers:
    app.logger.addHandler(log_handler)
app.logger.setLevel(logging.INFO)

# 配置OpenAI
openai.api_key = os.getenv('OPENAI_API_KEY')

# 用户模型
class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(80), unique=True, nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password_hash = db.Column(db.String(128), nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    def set_password(self, password):
        self.password_hash = generate_password_hash(password)

    def check_password(self, password):
        return check_password_hash(self.password_hash, password)

# 对话记录模型
class Conversation(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('user.id'), nullable=False)
    title = db.Column(db.String(200), nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

# 消息模型
class Message(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    conversation_id = db.Column(db.Integer, db.ForeignKey('conversation.id'), nullable=False)
    role = db.Column(db.String(20), nullable=False)  # 'user' or 'assistant'
    content = db.Column(db.Text, nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

# 上传文件模型
class UploadedFile(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('user.id'), nullable=False)
    filename = db.Column(db.String(255), nullable=False)
    file_path = db.Column(db.String(500), nullable=False)
    file_type = db.Column(db.String(100), nullable=False)
    file_size = db.Column(db.Integer, nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

# 创建数据库表
with app.app_context():
    db.create_all()
    # 开发环境默认创建测试账户，便于快速登录
    try:
        admin_user = User.query.filter_by(username='admin').first()
        if not admin_user:
            admin_user = User(username='admin', email='admin@example.com')
            admin_user.set_password('admin123')
            db.session.add(admin_user)
            db.session.commit()
            print("[seed] 已创建测试账号 admin / admin123")
        else:
            # 确保测试密码一致
            admin_user.set_password('admin123')
            db.session.commit()
            print("[seed] 已重置 admin 密码为 admin123")
    except Exception as e:
        print(f"[seed] 创建测试账号失败: {e}")

# 用户注册
@app.route('/api/register', methods=['POST'])
def register():
    try:
        data = request.get_json() or {}
        app.logger.info(f"[register] incoming: origin={request.headers.get('Origin')} data={{'username': {data.get('username')}, 'email': {data.get('email')}}}")

        if not data.get('username') or not data.get('email') or not data.get('password'):
            app.logger.warning("[register] missing fields")
            return jsonify({'error': '用户名、邮箱和密码都是必填项'}), 400
        
        # 检查用户是否已存在
        if User.query.filter_by(username=data['username']).first():
            app.logger.warning(f"[register] username exists: {data['username']}")
            return jsonify({'error': '用户名已存在'}), 400
        
        if User.query.filter_by(email=data['email']).first():
            app.logger.warning(f"[register] email exists: {data['email']}")
            return jsonify({'error': '邮箱已被注册'}), 400
        
        # 创建新用户
        user = User(
            username=data['username'],
            email=data['email']
        )
        user.set_password(data['password'])
        
        db.session.add(user)
        db.session.commit()
        app.logger.info(f"[register] success: uid={user.id} username={user.username}")
        return jsonify({'message': '注册成功'}), 201
    except Exception as e:
        app.logger.exception(f"[register] exception: {e}")
        db.session.rollback()
        return jsonify({'error': '服务器内部错误'}), 500

# 用户登录
@app.route('/api/login', methods=['POST'])
def login():
    try:
        data = request.get_json() or {}
        app.logger.info(f"[login] incoming: origin={request.headers.get('Origin')} username={data.get('username')}")
        
        if not data.get('username') or not data.get('password'):
            app.logger.warning("[login] missing fields")
            return jsonify({'error': '用户名和密码都是必填项'}), 400
        
        user = User.query.filter_by(username=data['username']).first()
        
        if user and user.check_password(data['password']):
            access_token = create_access_token(identity=user.id)
            app.logger.info(f"[login] success: uid={user.id} username={user.username}")
            return jsonify({
                'access_token': access_token,
                'user': {
                    'id': user.id,
                    'username': user.username,
                    'email': user.email
                }
            }), 200
        
        app.logger.warning(f"[login] invalid credentials for username={data.get('username')}")
        return jsonify({'error': '用户名或密码错误'}), 401
    except Exception as e:
        app.logger.exception(f"[login] exception: {e}")
        return jsonify({'error': '服务器内部错误'}), 500

# 全局异常日志
@app.errorhandler(Exception)
def handle_exception(e):
    app.logger.exception(f"[unhandled] {e}")
    return jsonify({'error': '服务器内部错误'}), 500

# 请求/响应详细日志
@app.before_request
def before_request_logging():
    g._start_ts = time.time()
    app.logger.info(
        f"[request] {request.method} {request.path} origin={request.headers.get('Origin')} host={request.host} ua={request.headers.get('User-Agent')} referer={request.headers.get('Referer')} headers={{'content-type': {request.headers.get('Content-Type')}, 'authorization': {'present' if request.headers.get('Authorization') else 'absent'}}}"
    )

@app.after_request
def after_request_logging(response):
    try:
        duration_ms = int((time.time() - getattr(g, '_start_ts', time.time())) * 1000)
    except Exception:
        duration_ms = -1
    response.headers.add('X-Server-Time-MS', str(duration_ms))
    app.logger.info(
        f"[response] {request.method} {request.path} -> {response.status_code} duration_ms={duration_ms} cors={{'acao': {response.headers.get('Access-Control-Allow-Origin')}, 'acah': {response.headers.get('Access-Control-Allow-Headers')}, 'acam': {response.headers.get('Access-Control-Allow-Methods')}, 'acac': {response.headers.get('Access-Control-Allow-Credentials')}}}"
    )
    return response

# 前端客户端日志上报
@app.route('/api/client-log', methods=['POST', 'OPTIONS'])
def client_log():
    if request.method == 'OPTIONS':
        return ('', 204)
    try:
        data = request.get_json() or {}
        level = (data.get('level') or 'info').lower()
        msg = data.get('message') or ''
        ctx = data.get('context') or {}
        line = f"[client] level={level} message={msg} context={ctx}"
        if level == 'error':
            app.logger.error(line)
        elif level == 'warning':
            app.logger.warning(line)
        else:
            app.logger.info(line)
        return jsonify({'ok': True}), 200
    except Exception as e:
        app.logger.exception(f"[client-log] exception: {e}")
        return jsonify({'ok': False}), 500

# 获取用户信息
@app.route('/api/user', methods=['GET'])
@jwt_required()
def get_user():
    user_id = get_jwt_identity()
    user = User.query.get(user_id)
    
    if not user:
        return jsonify({'error': '用户不存在'}), 404
    
    return jsonify({
        'id': user.id,
        'username': user.username,
        'email': user.email
    }), 200

# 创建新对话
@app.route('/api/conversations', methods=['POST'])
@jwt_required()
def create_conversation():
    user_id = get_jwt_identity()
    data = request.get_json()
    
    conversation = Conversation(
        user_id=user_id,
        title=data.get('title', '新对话')
    )
    
    db.session.add(conversation)
    db.session.commit()
    
    return jsonify({
        'id': conversation.id,
        'title': conversation.title,
        'created_at': conversation.created_at.isoformat()
    }), 201

# 获取用户的所有对话
@app.route('/api/conversations', methods=['GET'])
@jwt_required()
def get_conversations():
    user_id = get_jwt_identity()
    conversations = Conversation.query.filter_by(user_id=user_id).order_by(Conversation.created_at.desc()).all()
    
    return jsonify([{
        'id': conv.id,
        'title': conv.title,
        'created_at': conv.created_at.isoformat()
    } for conv in conversations]), 200

# 获取对话消息
@app.route('/api/conversations/<int:conversation_id>/messages', methods=['GET'])
@jwt_required()
def get_messages(conversation_id):
    user_id = get_jwt_identity()
    conversation = Conversation.query.filter_by(id=conversation_id, user_id=user_id).first()
    
    if not conversation:
        return jsonify({'error': '对话不存在'}), 404
    
    messages = Message.query.filter_by(conversation_id=conversation_id).order_by(Message.created_at.asc()).all()
    
    return jsonify([{
        'id': msg.id,
        'role': msg.role,
        'content': msg.content,
        'created_at': msg.created_at.isoformat()
    } for msg in messages]), 200

# 发送消息并获取AI回复
@app.route('/api/conversations/<int:conversation_id>/messages', methods=['POST'])
@jwt_required()
def send_message(conversation_id):
    user_id = get_jwt_identity()
    conversation = Conversation.query.filter_by(id=conversation_id, user_id=user_id).first()
    
    if not conversation:
        return jsonify({'error': '对话不存在'}), 404
    
    data = request.get_json()
    user_message = data.get('message', '')
    
    if not user_message:
        return jsonify({'error': '消息内容不能为空'}), 400
    
    # 保存用户消息
    user_msg = Message(
        conversation_id=conversation_id,
        role='user',
        content=user_message
    )
    db.session.add(user_msg)
    
    # 获取对话历史
    messages = Message.query.filter_by(conversation_id=conversation_id).order_by(Message.created_at.asc()).all()
    
    # 构建OpenAI消息格式
    openai_messages = []
    for msg in messages:
        openai_messages.append({
            'role': msg.role,
            'content': msg.content
        })
    
    try:
        # 调用OpenAI API
        response = openai.chat.completions.create(
            model="gpt-3.5-turbo",
            messages=openai_messages,
            max_tokens=1000,
            temperature=0.7
        )
        
        ai_response = response.choices[0].message.content
        
        # 保存AI回复
        ai_msg = Message(
            conversation_id=conversation_id,
            role='assistant',
            content=ai_response
        )
        db.session.add(ai_msg)
        db.session.commit()
        
        return jsonify({
            'user_message': {
                'id': user_msg.id,
                'role': 'user',
                'content': user_message,
                'created_at': user_msg.created_at.isoformat()
            },
            'ai_message': {
                'id': ai_msg.id,
                'role': 'assistant',
                'content': ai_response,
                'created_at': ai_msg.created_at.isoformat()
            }
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': f'AI服务调用失败: {str(e)}'}), 500

# 文件上传
@app.route('/api/upload', methods=['POST'])
@jwt_required()
def upload_file():
    user_id = get_jwt_identity()
    
    if 'file' not in request.files:
        return jsonify({'error': '没有选择文件'}), 400
    
    file = request.files['file']
    
    if file.filename == '':
        return jsonify({'error': '没有选择文件'}), 400
    
    if file:
        filename = secure_filename(file.filename)
        file_path = os.path.join('uploads', filename)
        
        # 确保上传目录存在
        os.makedirs('uploads', exist_ok=True)
        
        file.save(file_path)
        
        # 保存文件信息到数据库
        uploaded_file = UploadedFile(
            user_id=user_id,
            filename=filename,
            file_path=file_path,
            file_type=file.content_type,
            file_size=os.path.getsize(file_path)
        )
        
        db.session.add(uploaded_file)
        db.session.commit()
        
        return jsonify({
            'id': uploaded_file.id,
            'filename': filename,
            'file_type': file.content_type,
            'file_size': os.path.getsize(file_path),
            'created_at': uploaded_file.created_at.isoformat()
        }), 201

# 获取用户上传的文件
@app.route('/api/files', methods=['GET'])
@jwt_required()
def get_files():
    user_id = get_jwt_identity()
    files = UploadedFile.query.filter_by(user_id=user_id).order_by(UploadedFile.created_at.desc()).all()
    
    return jsonify([{
        'id': file.id,
        'filename': file.filename,
        'file_type': file.file_type,
        'file_size': file.file_size,
        'created_at': file.created_at.isoformat()
    } for file in files]), 200

# 删除文件
@app.route('/api/files/<int:file_id>', methods=['DELETE'])
@jwt_required()
def delete_file(file_id):
    user_id = get_jwt_identity()
    file = UploadedFile.query.filter_by(id=file_id, user_id=user_id).first()
    
    if not file:
        return jsonify({'error': '文件不存在'}), 404
    
    # 删除物理文件
    try:
        if os.path.exists(file.file_path):
            os.remove(file.file_path)
    except Exception as e:
        print(f"删除文件失败: {e}")
    
    # 删除数据库记录
    db.session.delete(file)
    db.session.commit()
    
    return jsonify({'message': '文件删除成功'}), 200

# 修改密码
@app.route('/api/user/password', methods=['PUT'])
@jwt_required()
def change_password():
    user_id = get_jwt_identity()
    user = User.query.get(user_id)
    
    if not user:
        return jsonify({'error': '用户不存在'}), 404
    
    data = request.get_json()
    old_password = data.get('old_password')
    new_password = data.get('new_password')
    
    if not old_password or not new_password:
        return jsonify({'error': '旧密码和新密码都是必填项'}), 400
    
    if not user.check_password(old_password):
        return jsonify({'error': '旧密码错误'}), 400
    
    if len(new_password) < 6:
        return jsonify({'error': '新密码长度至少6位'}), 400
    
    user.set_password(new_password)
    db.session.commit()
    
    return jsonify({'message': '密码修改成功'}), 200

# 删除对话
@app.route('/api/conversations/<int:conversation_id>', methods=['DELETE'])
@jwt_required()
def delete_conversation(conversation_id):
    user_id = get_jwt_identity()
    conversation = Conversation.query.filter_by(id=conversation_id, user_id=user_id).first()
    
    if not conversation:
        return jsonify({'error': '对话不存在'}), 404
    
    # 删除对话下的所有消息
    Message.query.filter_by(conversation_id=conversation_id).delete()
    
    # 删除对话
    db.session.delete(conversation)
    db.session.commit()
    
    return jsonify({'message': '对话删除成功'}), 200

# 更新对话标题
@app.route('/api/conversations/<int:conversation_id>', methods=['PUT'])
@jwt_required()
def update_conversation(conversation_id):
    user_id = get_jwt_identity()
    conversation = Conversation.query.filter_by(id=conversation_id, user_id=user_id).first()
    
    if not conversation:
        return jsonify({'error': '对话不存在'}), 404
    
    data = request.get_json()
    new_title = data.get('title')
    
    if not new_title:
        return jsonify({'error': '标题不能为空'}), 400
    
    conversation.title = new_title
    db.session.commit()
    
    return jsonify({
        'id': conversation.id,
        'title': conversation.title,
        'created_at': conversation.created_at.isoformat()
    }), 200

if __name__ == '__main__':
    app.run(debug=True, port=5000)
