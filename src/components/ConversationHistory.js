import React, { useState } from 'react';
import { MessageSquare, Trash2, Edit3, Check, X } from 'lucide-react';
import './ConversationHistory.css';

const ConversationHistory = ({ 
  conversations, 
  currentConversation, 
  onSelectConversation, 
  onDeleteConversation 
}) => {
  const [editingId, setEditingId] = useState(null);
  const [editTitle, setEditTitle] = useState('');

  const handleEdit = (conversation) => {
    setEditingId(conversation.id);
    setEditTitle(conversation.title);
  };

  const handleSaveEdit = async () => {
    if (!editTitle.trim()) return;
    
    try {
      // 这里应该调用API更新标题
      // await conversationAPI.updateConversation(editingId, editTitle);
      setEditingId(null);
      setEditTitle('');
    } catch (error) {
      console.error('更新标题失败:', error);
    }
  };

  const handleCancelEdit = () => {
    setEditingId(null);
    setEditTitle('');
  };

  const handleDelete = (conversationId, e) => {
    e.stopPropagation();
    if (window.confirm('确定要删除这个对话吗？')) {
      onDeleteConversation(conversationId);
    }
  };

  return (
    <div className="conversation-history">
      <div className="conversation-list">
        {conversations.length === 0 ? (
          <div className="empty-state">
            <MessageSquare size={48} />
            <p>还没有对话记录</p>
            <span>开始一个新的对话吧</span>
          </div>
        ) : (
          conversations.map((conversation) => (
            <div
              key={conversation.id}
              className={`conversation-item ${
                currentConversation?.id === conversation.id ? 'active' : ''
              }`}
              onClick={() => onSelectConversation(conversation)}
            >
              <div className="conversation-content">
                {editingId === conversation.id ? (
                  <div className="edit-form">
                    <input
                      type="text"
                      value={editTitle}
                      onChange={(e) => setEditTitle(e.target.value)}
                      className="edit-input"
                      autoFocus
                      onKeyDown={(e) => {
                        if (e.key === 'Enter') handleSaveEdit();
                        if (e.key === 'Escape') handleCancelEdit();
                      }}
                    />
                    <div className="edit-actions">
                      <button
                        className="edit-btn save"
                        onClick={(e) => {
                          e.stopPropagation();
                          handleSaveEdit();
                        }}
                      >
                        <Check size={16} />
                      </button>
                      <button
                        className="edit-btn cancel"
                        onClick={(e) => {
                          e.stopPropagation();
                          handleCancelEdit();
                        }}
                      >
                        <X size={16} />
                      </button>
                    </div>
                  </div>
                ) : (
                  <>
                    <div className="conversation-title">
                      <MessageSquare size={16} />
                      <span>{conversation.title}</span>
                    </div>
                    <div className="conversation-time">
                      {new Date(conversation.created_at).toLocaleDateString()}
                    </div>
                  </>
                )}
              </div>
              
              {editingId !== conversation.id && (
                <div className="conversation-actions">
                  <button
                    className="action-btn edit"
                    onClick={(e) => {
                      e.stopPropagation();
                      handleEdit(conversation);
                    }}
                    title="编辑标题"
                  >
                    <Edit3 size={14} />
                  </button>
                  <button
                    className="action-btn delete"
                    onClick={(e) => handleDelete(conversation.id, e)}
                    title="删除对话"
                  >
                    <Trash2 size={14} />
                  </button>
                </div>
              )}
            </div>
          ))
        )}
      </div>
    </div>
  );
};

export default ConversationHistory;
