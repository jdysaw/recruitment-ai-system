import axios from 'axios'
import { ElMessage } from 'element-plus'
import router from '@/router'

const request = axios.create({
  baseURL: '/api',
  timeout: 300000
})

// 请求拦截器
request.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token')
    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  (error) => Promise.reject(error)
)

// 响应拦截器
request.interceptors.response.use(
  (response) => response,
  (error) => {
    const status = error.response?.status
    const detail = error.response?.data?.detail || ''
    const message = detail || error.message || '请求失败'
    const isLoginRequest = error.config?.url?.includes('/auth/login')

    if (status === 401) {
      if (isLoginRequest) {
        ElMessage.error(message)
      } else {
        localStorage.removeItem('token')
        localStorage.removeItem('username')
        router.push('/login')
        ElMessage.error('登录已过期，请重新登录')
      }
    } else if (status === 403) {
      ElMessage.error(detail || '没有权限执行此操作')
    } else if (status === 404) {
      ElMessage.error(detail || '请求的资源不存在')
    } else if (status === 500) {
      ElMessage.error(detail || '服务器内部错误')
    } else {
      ElMessage.error(message)
    }

    return Promise.reject(error)
  }
)

export default request
