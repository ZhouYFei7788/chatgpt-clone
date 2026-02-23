import axios from 'axios';

// 使用相对路径，借助 CRA 的 proxy 转发，避免开发环境 CORS 问题
const API_BASE_URL = process.env.REACT_APP_API_URL || '/api';

// 创建axios实例
const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
  withCredentials: true,
});

// 请求拦截器 - 添加token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// 响应拦截器 - 处理错误
api.interceptors.response.use(
  (response) => response,
  (error) => {
    try {
      fetch('/api/client-log', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          level: 'error',
          message: 'axios response error',
          context: {
            request: {
              url: error?.config?.url,
              method: error?.config?.method,
              baseURL: error?.config?.baseURL,
              headers: error?.config?.headers,
            },
            response: {
              status: error?.response?.status,
              headers: error?.response?.headers,
              data: error?.response?.data,
            },
            message: error?.message,
          },
        }),
      }).catch(() => {});
    } catch (e) {}
    if (error.response?.status === 401) {
      localStorage.removeItem('token');
      localStorage.removeItem('user');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

// 用户相关API
export const authAPI = {
  // 用户注册
  register: (userData) => api.post('/register', userData),
  
  // 用户登录
  login: (credentials) => api.post('/login', credentials),
  
  // 获取用户信息
  getUser: () => api.get('/user'),
  
  // 修改密码
  changePassword: (passwordData) => api.put('/user/password', passwordData),
};

// 对话相关API
export const conversationAPI = {
  // 创建新对话
  createConversation: (title) => api.post('/conversations', { title }),
  
  // 获取用户的所有对话
  getConversations: () => api.get('/conversations'),
  
  // 获取对话消息
  getMessages: (conversationId) => api.get(`/conversations/${conversationId}/messages`),
  
  // 发送消息
  sendMessage: (conversationId, message) => 
    api.post(`/conversations/${conversationId}/messages`, { message }),
  
  // 删除对话
  deleteConversation: (conversationId) => api.delete(`/conversations/${conversationId}`),
  
  // 更新对话标题
  updateConversation: (conversationId, title) => 
    api.put(`/conversations/${conversationId}`, { title }),
};

// 文件相关API
export const fileAPI = {
  // 上传文件
  uploadFile: (file) => {
    const formData = new FormData();
    formData.append('file', file);
    return api.post('/upload', formData, {
      headers: {
        'Content-Type': 'multipart/form-data',
      },
    });
  },
  
  // 获取用户上传的文件
  getFiles: () => api.get('/files'),
  
  // 删除文件
  deleteFile: (fileId) => api.delete(`/files/${fileId}`),
};

export default api;
