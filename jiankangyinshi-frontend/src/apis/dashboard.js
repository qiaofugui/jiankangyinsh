import request from '../utils/request.js'

export function getUserOverviewApi(signal) {
  return request.get('/dashboard/user/overview', { signal })
}

export function getAdminStatsApi(signal) {
  return request.get('/dashboard/admin/stats', { signal })
}

export function getAdminChartsApi(signal) {
  return request.get('/dashboard/admin/charts', { signal })
}
