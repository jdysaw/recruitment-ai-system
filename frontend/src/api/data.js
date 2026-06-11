// 2. 数据概览模块 API
import request from './request'

export const dataAPI = {
  getOverview: () => request.get('/data/overview'),
  getJobs: (params) => request.get('/data/jobs', { params }),
  getFilters: () => request.get('/data/filters')
}
