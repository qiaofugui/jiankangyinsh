import request from '../utils/request.js'

export function getRecommendRecordListApi(params, signal) {
  return request.get('/recommend/record/list', { params, signal })
}

export function getMyRecommendRecordListApi(params, signal) {
  return request.get('/recommend/record/mine', { params, signal })
}

export function getTodayRecommendationApi(signal) {
  return request.get('/recommend/record/today', { signal, timeout: 120000 })
}

export function generateRecommendationApi(signal) {
  return request.post('/recommend/record/generate', null, { signal, timeout: 120000 })
}

export function generateCustomRecommendationApi(userRequest, signal) {
  return request.post('/recommend/record/custom', { userRequest }, { signal, timeout: 120000 })
}

export function submitRecommendationFeedbackApi(recordId, feedback, signal) {
  return request.post('/recommend/record/feedback', { recordId, feedback }, { signal })
}
