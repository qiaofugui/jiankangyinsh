import { defineStore } from 'pinia'
import { computed, ref, shallowRef } from 'vue'
import { buildMenuItems, firstMenuPage } from '../router/menus.js'

/**
 * 保存登录会话并由后端角色和菜单生成可访问的页面。
 */
export const useAuthStore = defineStore('auth', () => {
  const currentUser = ref(null)
  const token = shallowRef('')
  const menus = shallowRef(null)

  const isLoggedIn = computed(() => Boolean(currentUser.value && token.value && Array.isArray(menus.value)))
  const area = computed(() => {
    if (hasRole('admin'))
      return 'admin'
    if (hasRole('user'))
      return 'user'
    return null
  })
  const menuItems = computed(() => area.value ? buildMenuItems(menus.value, area.value) : [])
  const homePath = computed(() => isLoggedIn.value ? firstMenuPage(menuItems.value) ?? '/404' : '/login')

  function hasRole(...roles) {
    const owned = currentUser.value?.roles ?? []
    return isLoggedIn.value && roles.some(role => owned.includes(role))
  }

  function login(res = {}) {
    if (!res.token || !res.userInfo?.username || !Array.isArray(res.userInfo.roles) || !Array.isArray(res.menus))
      throw new Error('登录响应缺少用户信息、令牌或菜单')

    currentUser.value = {
      userInfo: res.userInfo,
      roles: res.userInfo.roles.map(role => role.toLowerCase()),
    }
    menus.value = res.menus
    token.value = res.token
  }

  function logout() {
    currentUser.value = null
    token.value = ''
    menus.value = null
  }

  return { currentUser, token, menus, isLoggedIn, area, menuItems, homePath, hasRole, login, logout }
}, {
  // pinia-plugin-persistedstate：默认 localStorage，key 为 store id
  persist: true,
})
