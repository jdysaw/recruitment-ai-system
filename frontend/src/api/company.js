// 7. 企业画像模块 API
import request from './request'

export const companyAPI = {
  getList: () => request.get('/company/list'),
  getProfile: (name) => request.get('/company/profile', { params: { name } })
}
