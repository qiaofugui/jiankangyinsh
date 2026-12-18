import request from '../utils/request.js'

export function getHealthProfileListApi(params, signal) {
  return request.get('/health-profile/list', { params, signal })
}

export function getMyHealthProfileApi(signal) {
  return request.get('/health-profile/mine', { signal })
}

export function saveMyHealthProfileApi(data, signal) {
  return request.post('/health-profile/mine', data, { signal })
}
