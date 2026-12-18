import request from '../utils/request.js'

export function getUserListApi(params, signal) {
  return request.get('/user/list', { params, signal })
}

export function addUserApi(data) {
  return request.post('/user/add', data)
}

export function updateUserApi(data) {
  return request.put('/user/put', data)
}

export function deleteUserApi(id) {
  return request.delete(`/user/del/${id}`)
}

export function resetUserPasswordApi(id, data) {
  return request.post(`/user/rest-pwd/${id}`, data)
}
