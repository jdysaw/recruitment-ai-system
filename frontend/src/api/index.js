// 统一导出 8 个业务 API 模块
export { authAPI } from './auth'
export { dataAPI } from './data'
export { vizAPI } from './visualization'
export { mlAPI } from './ml'
export { aiAPI } from './ai'
export { resumeAPI } from './resume'
export { companyAPI } from './company'
export { reportAPI } from './report'

// 默认导出 axios 实例（兼容旧代码）
export { default as request } from './request'
