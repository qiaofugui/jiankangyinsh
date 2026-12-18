import request from '../utils/request.js'

export function updateProfileApi(data) {
  return request.put('/auth/profile', data)
}

export function loginApi(credentials) {
  return request.post('/auth/login', credentials, {
    headers: { Authorization: false },
  })
}
