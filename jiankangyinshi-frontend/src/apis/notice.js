import request from '../utils/request.js'

export function getActiveNoticesApi(signal) {
  return request.get('/notice/active', { signal })
}

export function getNoticeListApi(params, signal) {
  return request.get('/notice/list', { params, signal })
}

export function getNoticeApi(id, signal) {
  return request.get(`/notice/${id}`, { signal })
}

export function addNoticeApi(data) {
  return request.post('/notice/add', data)
}

export function updateNoticeApi(data) {
  return request.put('/notice/update', data)
}

export function deleteNoticeApi(id) {
  return request.delete(`/notice/${id}`)
}
