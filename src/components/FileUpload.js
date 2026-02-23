import React, { useState, useCallback } from 'react';
import { useDropzone } from 'react-dropzone';
import { Upload, Trash2, X, CheckCircle, AlertCircle } from 'lucide-react';
import './FileUpload.css';

const FileUpload = ({ onClose, onUpload, uploadedFiles, onDeleteFile }) => {
  const [uploading, setUploading] = useState(false);
  const [uploadStatus, setUploadStatus] = useState(null);

  const onDrop = useCallback(async (acceptedFiles) => {
    if (acceptedFiles.length === 0) return;

    setUploading(true);
    setUploadStatus(null);

    try {
      for (const file of acceptedFiles) {
        await onUpload(file);
      }
      setUploadStatus({ type: 'success', message: '文件上传成功！' });
    } catch (error) {
      setUploadStatus({ 
        type: 'error', 
        message: error.response?.data?.error || '文件上传失败' 
      });
    } finally {
      setUploading(false);
    }
  }, [onUpload]);

  const { getRootProps, getInputProps, isDragActive } = useDropzone({
    onDrop,
    accept: {
      'text/*': ['.txt', '.md', '.csv', '.json', '.xml'],
      'application/pdf': ['.pdf'],
      'application/msword': ['.doc'],
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document': ['.docx'],
      'image/*': ['.png', '.jpg', '.jpeg', '.gif', '.webp'],
    },
    maxSize: 10 * 1024 * 1024, // 10MB
    multiple: true
  });

  const formatFileSize = (bytes) => {
    if (bytes === 0) return '0 Bytes';
    const k = 1024;
    const sizes = ['Bytes', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  };

  const getFileIcon = (fileType) => {
    if (fileType.startsWith('image/')) {
      return '🖼️';
    } else if (fileType.includes('pdf')) {
      return '📄';
    } else if (fileType.includes('word') || fileType.includes('document')) {
      return '📝';
    } else if (fileType.includes('text')) {
      return '📄';
    } else {
      return '📁';
    }
  };

  return (
    <div className="file-upload-modal">
      <div className="file-upload-overlay" onClick={onClose} />
      <div className="file-upload-content">
        <div className="file-upload-header">
          <h3>文件管理</h3>
          <button className="close-btn" onClick={onClose}>
            <X size={20} />
          </button>
        </div>

        <div className="file-upload-body">
          {/* 上传区域 */}
          <div
            {...getRootProps()}
            className={`upload-zone ${isDragActive ? 'active' : ''} ${uploading ? 'uploading' : ''}`}
          >
            <input {...getInputProps()} />
            <div className="upload-content">
              <Upload size={48} />
              <h4>
                {uploading 
                  ? '上传中...' 
                  : isDragActive 
                    ? '释放文件到此处' 
                    : '拖拽文件到此处或点击选择文件'
                }
              </h4>
              <p>支持 PDF、Word、图片、文本文件，最大 10MB</p>
            </div>
          </div>

          {/* 上传状态 */}
          {uploadStatus && (
            <div className={`upload-status ${uploadStatus.type}`}>
              {uploadStatus.type === 'success' ? (
                <CheckCircle size={20} />
              ) : (
                <AlertCircle size={20} />
              )}
              <span>{uploadStatus.message}</span>
            </div>
          )}

          {/* 已上传文件列表 */}
          {uploadedFiles.length > 0 && (
            <div className="uploaded-files">
              <h4>已上传文件</h4>
              <div className="file-list">
                {uploadedFiles.map((file) => (
                  <div key={file.id} className="file-item">
                    <div className="file-info">
                      <span className="file-icon">
                        {getFileIcon(file.file_type)}
                      </span>
                      <div className="file-details">
                        <div className="file-name">{file.filename}</div>
                        <div className="file-meta">
                          {formatFileSize(file.file_size)} • {' '}
                          {new Date(file.created_at).toLocaleDateString()}
                        </div>
                      </div>
                    </div>
                    <button
                      className="delete-file-btn"
                      onClick={() => onDeleteFile(file.id)}
                      title="删除文件"
                    >
                      <Trash2 size={16} />
                    </button>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default FileUpload;
