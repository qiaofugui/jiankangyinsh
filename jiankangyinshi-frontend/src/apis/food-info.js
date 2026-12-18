import request from '../utils/request.js'

export function getFoodInfoListApi(params, signal) {
  return request.get('/food-info/list', { params, signal })
}

export function getFoodInfoApi(id, signal) {
  return request.get(`/food-info/${id}`, { signal })
}

export function addFoodInfoApi(data) {
  return request.post('/food-info/add', data)
}

export function updateFoodInfoApi(data) {
  return request.put('/food-info/update', data)
}

export function deleteFoodInfoApi(id) {
  return request.delete(`/food-info/del/${id}`)
}
