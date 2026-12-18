import axios from 'axios'
import { ElMessage } from 'element-plus'
import { useAuthStore } from '../stores/auth.js'

const request = axios.create({
  baseURL: '/api',
  allowAbsoluteUrls: false,
  timeout: 10000,
})

let handleUnauthorized

export function setupRequestAuth(router) {
  const auth = useAuthStore()
  let redirecting

  handleUnauthorized = async (config) => {
    const authorization = config?.headers?.get('Authorization')
    // Login requests explicitly disable authentication and keep their own error message.
    if (authorization === false)
      return false

    // A response from an old session must not clear a newly established session.
    if (auth.token && authorization !== `Bearer ${auth.token}`)
      return true

    if (redirecting) {
      await redirecting
      return true
    }

    const route = router.currentRoute.value
    const hadSession = Boolean(auth.token || auth.currentUser || auth.menus)
    auth.logout()

    // Keep an existing redirect intact when more requests fail after logout.
    if (route.path === '/login')
      return true

    if (hadSession)
      ElMessage.error('登录已失效，请重新登录')

    redirecting = router.replace({ path: '/login', query: { redirect: route.fullPath } })
    try {
      await redirecting
    }
    finally {
      redirecting = undefined
    }
    return true
  }
}

request.interceptors.request.use((config) => {
  const { token } = useAuthStore()
  if (token)
    config.headers.set('Authorization', `Bearer ${token}`, false)

  return config
})

request.interceptors.response.use((response) => {
  const { data } = response
  if (typeof data?.code !== 'number')
    return data

  if (data.code !== 200)
    throw new axios.AxiosError(data.message || '请求失败', undefined, response.config, response.request, response)

  return data.data
})

request.interceptors.response.use(undefined, async (error) => {
  const unauthorized = error.response?.status === 401 || error.response?.data?.code === 401
  if (!axios.isCancel(error) && unauthorized && handleUnauthorized && await handleUnauthorized(error.config))
    throw error

  if (!axios.isCancel(error)) {
    const message = error.response?.data?.message || error.message || '请求失败，请稍后重试'
    ElMessage.error(message)
  }

  throw error
})

export default request
