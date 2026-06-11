// 3. 可视化模块 API
import request from './request'

export const vizAPI = {
  getSalary: () => request.get('/visualization/salary'),
  getCitySalary: () => request.get('/visualization/city-salary'),
  getEducation: () => request.get('/visualization/education'),
  getExperienceSalary: () => request.get('/visualization/experience-salary'),
  getPositionDemand: () => request.get('/visualization/position-demand'),
  getWordCloud: (data) => request.post('/visualization/wordcloud', data),
  getCityDemand: () => request.get('/visualization/city-demand'),
  getIndustry: () => request.get('/visualization/industry')
}
