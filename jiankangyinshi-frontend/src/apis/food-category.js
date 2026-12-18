import request from '../utils/request.js'

export function getFoodCategoryTreeApi(signal) {
  return request.get('/food/category/tree', { signal })
}

export function addFoodCategoryApi(data) {
  return request.post('/food/category/add', data)
}

export function updateFoodCategoryApi(data) {
  return request.put('/food/category/update', data)
}

export function deleteFoodCategoryApi(id) {
  return request.delete(`/food/category/del/${id}`)
}
