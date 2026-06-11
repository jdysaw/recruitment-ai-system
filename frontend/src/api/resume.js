// 6. 简历匹配模块 API
import request from './request'

export const resumeAPI = {
  upload: (formData) => request.post('/resume/upload', formData, {
    headers: { 'Content-Type': 'multipart/form-data' }
  }),
  recommend: (params) => request.post('/resume/recommend', null, { params })
}
