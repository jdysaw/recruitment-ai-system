// 4. 机器学习模块 API
import request from './request'

export const mlAPI = {
  kmeans: (data) => request.post('/ml/kmeans', data),
  nnTrain: (data) => request.post('/ml/nn-train', data),
  nnProgress: (taskId) => request.get(`/ml/nn-progress/${taskId}`),
  nnPredict: (data) => request.post('/ml/nn-predict', data),
  salaryPredict: (data) => request.post('/ml/salary-predict', data)
}
