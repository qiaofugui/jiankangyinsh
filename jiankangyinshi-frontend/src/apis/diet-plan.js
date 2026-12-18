import request from '../utils/request.js'

export function getDietPlanListApi(params, signal) {
  return request.get('/diet-plan/list', { params, signal })
}

export function getDietPlanApi(id, signal) {
  return request.get(`/diet-plan/${id}`, { signal })
}

export function deleteDietPlanApi(id) {
  return request.delete(`/diet-plan/${id}`)
}

export function generateDietPlanApi(recordId, signal) {
  return request.post(`/diet-plan/from-recommend/${recordId}`, null, { signal })
}

export function getMyDietPlansApi(params, signal) {
  return request.get('/diet-plan/my', { params, signal })
}

export function generateMyDietPlanApi(foodDescription, signal) {
  return request.post('/diet-plan/ai-generate', { foodDescription }, { params: { preview: true }, signal, timeout: 120000 })
}

export function addDietPlanApi(plan, signal) {
  return request.post('/diet-plan/add', plan, { signal })
}

export function completeDietPlanApi(id, signal) {
  return request.put(`/diet-plan/${id}/complete`, null, { signal })
}
