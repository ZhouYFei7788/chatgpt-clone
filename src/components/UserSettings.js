import React, { useState } from 'react';
import { X, User, Lock, LogOut, CheckCircle, AlertCircle } from 'lucide-react';
import { authAPI } from '../services/api';
import { logout } from '../utils/auth';
import './UserSettings.css';

const UserSettings = ({ user, onClose, onLogout }) => {
  const [activeTab, setActiveTab] = useState('profile');
  const [passwordData, setPasswordData] = useState({
    old_password: '',
    new_password: '',
    confirm_password: ''
  });
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState(null);

  const handlePasswordChange = (e) => {
    setPasswordData({
      ...passwordData,
      [e.target.name]: e.target.value
    });
  };

  const handlePasswordSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setMessage(null);

    if (passwordData.new_password !== passwordData.confirm_password) {
      setMessage({ type: 'error', text: '两次输入的新密码不一致' });
      setLoading(false);
      return;
    }

    if (passwordData.new_password.length < 6) {
      setMessage({ type: 'error', text: '新密码长度至少6位' });
      setLoading(false);
      return;
    }

    try {
      await authAPI.changePassword({
        old_password: passwordData.old_password,
        new_password: passwordData.new_password
      });
      
      setMessage({ type: 'success', text: '密码修改成功！' });
      setPasswordData({
        old_password: '',
        new_password: '',
        confirm_password: ''
      });
    } catch (error) {
      setMessage({ 
        type: 'error', 
        text: error.response?.data?.error || '密码修改失败' 
      });
    } finally {
      setLoading(false);
    }
  };

  const handleLogout = () => {
    logout();
    onLogout();
  };

  return (
    <div className="user-settings-modal">
      <div className="user-settings-overlay" onClick={onClose} />
      <div className="user-settings-content">
        <div className="user-settings-header">
          <h3>用户设置</h3>
          <button className="close-btn" onClick={onClose}>
            <X size={20} />
          </button>
        </div>

        <div className="user-settings-body">
          <div className="settings-tabs">
            <button
              className={`tab-btn ${activeTab === 'profile' ? 'active' : ''}`}
              onClick={() => setActiveTab('profile')}
            >
              <User size={16} />
              个人信息
            </button>
            <button
              className={`tab-btn ${activeTab === 'password' ? 'active' : ''}`}
              onClick={() => setActiveTab('password')}
            >
              <Lock size={16} />
              修改密码
            </button>
          </div>

          <div className="settings-content">
            {activeTab === 'profile' && (
              <div className="profile-section">
                <h4>个人信息</h4>
                <div className="profile-info">
                  <div className="info-item">
                    <label>用户名</label>
                    <div className="info-value">{user.username}</div>
                  </div>
                  <div className="info-item">
                    <label>邮箱</label>
                    <div className="info-value">{user.email}</div>
                  </div>
                  <div className="info-item">
                    <label>注册时间</label>
                    <div className="info-value">
                      {new Date().toLocaleDateString()}
                    </div>
                  </div>
                </div>
              </div>
            )}

            {activeTab === 'password' && (
              <div className="password-section">
                <h4>修改密码</h4>
                <form onSubmit={handlePasswordSubmit}>
                  <div className="form-group">
                    <label htmlFor="old_password">当前密码</label>
                    <input
                      type="password"
                      id="old_password"
                      name="old_password"
                      value={passwordData.old_password}
                      onChange={handlePasswordChange}
                      className="form-input"
                      placeholder="请输入当前密码"
                      required
                    />
                  </div>

                  <div className="form-group">
                    <label htmlFor="new_password">新密码</label>
                    <input
                      type="password"
                      id="new_password"
                      name="new_password"
                      value={passwordData.new_password}
                      onChange={handlePasswordChange}
                      className="form-input"
                      placeholder="请输入新密码"
                      required
                    />
                  </div>

                  <div className="form-group">
                    <label htmlFor="confirm_password">确认新密码</label>
                    <input
                      type="password"
                      id="confirm_password"
                      name="confirm_password"
                      value={passwordData.confirm_password}
                      onChange={handlePasswordChange}
                      className="form-input"
                      placeholder="请再次输入新密码"
                      required
                    />
                  </div>

                  {message && (
                    <div className={`message ${message.type}`}>
                      {message.type === 'success' ? (
                        <CheckCircle size={16} />
                      ) : (
                        <AlertCircle size={16} />
                      )}
                      <span>{message.text}</span>
                    </div>
                  )}

                  <button
                    type="submit"
                    className="submit-btn"
                    disabled={loading}
                  >
                    {loading ? '修改中...' : '修改密码'}
                  </button>
                </form>
              </div>
            )}
          </div>

          <div className="settings-footer">
            <button className="logout-btn" onClick={handleLogout}>
              <LogOut size={16} />
              退出登录
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default UserSettings;
