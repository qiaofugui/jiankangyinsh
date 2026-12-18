import request from '../utils/request.js'

export function getFoodRecipeListApi(params, signal) {
  return request.get('/food-recipe/list', { params, signal })
}

export function addFoodRecipeApi(data) {
  return request.post('/food-recipe/add', data)
}

export function getFoodRecipeApi(id, signal) {
  return request.get(`/food-recipe/${id}`, { signal })
}

export function updateFoodRecipeApi(data) {
  return request.put('/food-recipe/update', data)
}

export function deleteFoodRecipeApi(id) {
  return request.delete(`/food-recipe/del/${id}`)
}
