// 8. 报告导出模块 API
import request from './request'

export const reportAPI = {
  generate: (data) => request.post('/report/generate', data)
}
