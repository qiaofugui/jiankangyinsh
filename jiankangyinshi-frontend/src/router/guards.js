import { watch } from 'vue'
import { useAuthStore } from '~/stores/auth'
import { firstMenuPage } from './menus.js'

/**
 * 注册全局路由守卫。
 * router 实例由 ViteSSG 内部创建，这里只负责挂守卫。
 */
export function setupRouterGuards({ router, isClient }) {
  if (!isClient)
    return

  const auth = useAuthStore()
  let removeRoutes = []

  function registerItems(items, area) {
    for (const item of items) {
      const page = item.children
        ? { redirect: firstMenuPage(item.children) }
        : { component: item.component }

      removeRoutes.push(router.addRoute(area, {
        ...page,
        name: item.index,
        path: item.index,
        meta: { title: item.title },
      }))

      if (item.children)
        registerItems(item.children, area)
    }
  }

  // 登录后立即注册，刷新时先恢复路由再解析地址。
  watch(() => auth.menuItems, (items) => {
    removeRoutes.forEach(remove => remove())
    removeRoutes = []
    registerItems(items, auth.area)
  }, { immediate: true, flush: 'sync' })

  router.beforeEach((to) => {
    const area = to.path.split('/')[1].toLowerCase()
    if (area !== 'admin' && area !== 'user')
      return true

    if (!auth.isLoggedIn) {
      return { path: '/login', query: { redirect: to.fullPath } }
    }

    if (area !== auth.area || to.name === area)
      return auth.homePath

    return true
  })
}
