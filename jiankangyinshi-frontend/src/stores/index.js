import { createPinia } from 'pinia'
import piniaPluginPersistedstate from 'pinia-plugin-persistedstate'

/**
 * 创建并安装 Pinia。
 *
 * 两件事：
 * 1. 持久化插件内部直接读 window.localStorage，SSG 预渲染阶段（Node）没有 window，所以只在客户端注册
 * 2. 通过 vite-ssg 的 initialState 完成服务端 → 客户端的状态传递
 */
export function setupPinia({ app, initialState }) {
  const pinia = createPinia()

  if (!import.meta.env.SSR)
    pinia.use(piniaPluginPersistedstate)

  app.use(pinia)

  if (import.meta.env.SSR) {
    if (initialState)
      initialState.pinia = pinia.state.value
  }
  else if (initialState?.pinia) {
    pinia.state.value = initialState.pinia
  }
}
