import React, { useState, useEffect, useRef } from 'react';
import { Send, Plus, Settings, Upload, MoreVertical } from 'lucide-react';
import { conversationAPI, fileAPI } from '../services/api';
import { logout } from '../utils/auth';
import FileUpload from './FileUpload';
import ConversationHistory from './ConversationHistory';
import UserSettings from './UserSettings';
import './ChatInterface.css';

const ChatInterface = ({ user, onLogout }) => {
  const [conversations, setConversations] = useState([]);
  const [currentConversation, setCurrentConversation] = useState(null);
  const [messages, setMessages] = useState([]);
  const [inputMessage, setInputMessage] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [showSidebar, setShowSidebar] = useState(true);
  const [showFileUpload, setShowFileUpload] = useState(false);
  const [showSettings, setShowSettings] = useState(false);
  const [uploadedFiles, setUploadedFiles] = useState([]);
  
  const messagesEndRef = useRef(null);

  // 滚动到底部
  const scrollToBottom = () => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  };

  useEffect(() => {
    scrollToBottom();
  }, [messages]);

  // 加载对话列表
  useEffect(() => {
    loadConversations();
    loadFiles();
  }, []);

  const loadConversations = async () => {
    try {
      const response = await conversationAPI.getConversations();
      setConversations(response.data);
    } catch (error) {
      console.error('加载对话失败:', error);
    }
  };

  const loadFiles = async () => {
    try {
      const response = await fileAPI.getFiles();
      setUploadedFiles(response.data);
    } catch (error) {
      console.error('加载文件失败:', error);
    }
  };

  // 创建新对话
  const createNewConversation = async () => {
    try {
      const response = await conversationAPI.createConversation('新对话');
      const newConversation = response.data;
      setConversations([newConversation, ...conversations]);
      setCurrentConversation(newConversation);
      setMessages([]);
    } catch (error) {
      console.error('创建对话失败:', error);
    }
  };

  // 选择对话
  const selectConversation = async (conversation) => {
    setCurrentConversation(conversation);
    try {
      const response = await conversationAPI.getMessages(conversation.id);
      setMessages(response.data);
    } catch (error) {
      console.error('加载消息失败:', error);
    }
  };

  // 发送消息
  const sendMessage = async (e) => {
    e.preventDefault();
    if (!inputMessage.trim() || isLoading) return;

    // 如果没有当前对话，先创建一个
    let conversation = currentConversation;
    if (!conversation) {
      try {
        const response = await conversationAPI.createConversation('新对话');
        conversation = response.data;
        setCurrentConversation(conversation);
        setConversations([conversation, ...conversations]);
      } catch (error) {
        console.error('创建对话失败:', error);
        return;
      }
    }

    const userMessage = inputMessage.trim();
    setInputMessage('');
    setIsLoading(true);

    // 添加用户消息到界面
    const newUserMessage = {
      id: Date.now(),
      role: 'user',
      content: userMessage,
      created_at: new Date().toISOString()
    };
    setMessages(prev => [...prev, newUserMessage]);

    try {
      const response = await conversationAPI.sendMessage(conversation.id, userMessage);
      const { user_message, ai_message } = response.data;
      
      // 更新消息列表
      setMessages(prev => {
        const updated = prev.filter(msg => msg.id !== newUserMessage.id);
        return [...updated, user_message, ai_message];
      });

      // 更新对话标题（如果是第一条消息）
      if (messages.length === 0) {
        const newTitle = userMessage.length > 20 ? userMessage.substring(0, 20) + '...' : userMessage;
        await conversationAPI.updateConversation(conversation.id, newTitle);
        loadConversations();
      }
    } catch (error) {
      console.error('发送消息失败:', error);
      // 移除失败的用户消息
      setMessages(prev => prev.filter(msg => msg.id !== newUserMessage.id));
    } finally {
      setIsLoading(false);
    }
  };

  // 删除对话
  const deleteConversation = async (conversationId) => {
    try {
      await conversationAPI.deleteConversation(conversationId);
      setConversations(prev => prev.filter(conv => conv.id !== conversationId));
      
      if (currentConversation?.id === conversationId) {
        setCurrentConversation(null);
        setMessages([]);
      }
    } catch (error) {
      console.error('删除对话失败:', error);
    }
  };

  // 处理文件上传
  const handleFileUpload = async (file) => {
    try {
      const response = await fileAPI.uploadFile(file);
      setUploadedFiles(prev => [response.data, ...prev]);
      setShowFileUpload(false);
    } catch (error) {
      console.error('文件上传失败:', error);
    }
  };

  // 删除文件
  const handleFileDelete = async (fileId) => {
    try {
      await fileAPI.deleteFile(fileId);
      setUploadedFiles(prev => prev.filter(file => file.id !== fileId));
    } catch (error) {
      console.error('删除文件失败:', error);
    }
  };

  // 处理登出
  const handleLogout = () => {
    logout();
    onLogout();
  };

  return (
    <div className="chat-interface">
      {/* 侧边栏 */}
      <div className={`sidebar ${showSidebar ? 'show' : ''}`}>
        <div className="sidebar-header">
          <button 
            className="new-chat-btn"
            onClick={createNewConversation}
            title="新建对话"
          >
            <Plus size={20} />
            新建对话
          </button>
        </div>

        <ConversationHistory
          conversations={conversations}
          currentConversation={currentConversation}
          onSelectConversation={selectConversation}
          onDeleteConversation={deleteConversation}
        />

        <div className="sidebar-footer">
          <button 
            className="sidebar-btn"
            onClick={() => setShowFileUpload(true)}
            title="上传文件"
          >
            <Upload size={20} />
          </button>
          <button 
            className="sidebar-btn"
            onClick={() => setShowSettings(true)}
            title="设置"
          >
            <Settings size={20} />
          </button>
          <button 
            className="sidebar-btn"
            onClick={handleLogout}
            title="退出登录"
          >
            退出
          </button>
        </div>
      </div>

      {/* 主聊天区域 */}
      <div className="chat-main">
        <div className="chat-header">
          <button 
            className="sidebar-toggle"
            onClick={() => setShowSidebar(!showSidebar)}
          >
            <MoreVertical size={20} />
          </button>
          <h2>{currentConversation?.title || 'ChatGPT 克隆'}</h2>
        </div>

        <div className="messages-container">
          {messages.length === 0 ? (
            <div className="welcome-message">
              <h3>欢迎使用 ChatGPT 克隆</h3>
              <p>开始一个新的对话，或者从左侧选择一个历史对话</p>
            </div>
          ) : (
            messages.map((message) => (
              <div key={message.id} className={`message ${message.role}`}>
                <div className="message-content">
                  <div className="message-text">
                    {message.content.split('\n').map((line, index) => (
                      <p key={index}>{line}</p>
                    ))}
                  </div>
                  <div className="message-time">
                    {new Date(message.created_at).toLocaleTimeString()}
                  </div>
                </div>
              </div>
            ))
          )}
          {isLoading && (
            <div className="message assistant">
              <div className="message-content">
                <div className="typing-indicator">
                  <span></span>
                  <span></span>
                  <span></span>
                </div>
              </div>
            </div>
          )}
          <div ref={messagesEndRef} />
        </div>

        <form className="input-form" onSubmit={sendMessage}>
          <div className="input-container">
            <input
              type="text"
              value={inputMessage}
              onChange={(e) => setInputMessage(e.target.value)}
              placeholder="输入消息..."
              disabled={isLoading}
              className="message-input"
            />
            <button 
              type="submit" 
              disabled={!inputMessage.trim() || isLoading}
              className="send-button"
            >
              <Send size={20} />
            </button>
          </div>
        </form>
      </div>

      {/* 文件上传模态框 */}
      {showFileUpload && (
        <FileUpload
          onClose={() => setShowFileUpload(false)}
          onUpload={handleFileUpload}
          uploadedFiles={uploadedFiles}
          onDeleteFile={handleFileDelete}
        />
      )}

      {/* 用户设置模态框 */}
      {showSettings && (
        <UserSettings
          user={user}
          onClose={() => setShowSettings(false)}
          onLogout={handleLogout}
        />
      )}
    </div>
  );
};

export default ChatInterface;
