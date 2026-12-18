import { ID_INJECTION_KEY } from 'element-plus'
import { ViteSSG } from 'vite-ssg'

// import "~/styles/element/index.scss";

// import ElementPlus from "element-plus";
// import all element css, uncommented next line
// import "element-plus/dist/index.css";

// or use cdn, uncomment cdn link in `index.html`

import App from './App.vue'
import { routes } from './router'
import { setupRouterGuards } from './router/guards'
import { setupPinia } from './stores'
import { setupRequestAuth } from './utils/request'

import '~/styles/index.scss'

import 'uno.css'
// If you want to use ElMessage, import it.
import 'element-plus/theme-chalk/src/message.scss'
import 'element-plus/theme-chalk/src/message-box.scss'
import 'element-plus/theme-chalk/src/overlay.scss' // the modal class for message box

// if you do not need ssg:
// import { createApp } from "vue";

// const app = createApp(App);
// app.use(createRouter({
//   history: createWebHistory(),
//   routes,
// }))
// // app.use(ElementPlus);
// app.mount("#app");

// https://github.com/antfu/vite-ssg
export const createApp = ViteSSG(
  App,
  {
    routes,
    base: import.meta.env.BASE_URL,
  },
  ({ app, router, initialState, isClient }) => {
    app.provide(ID_INJECTION_KEY, { prefix: 0, current: 0 })
    // 顺序不能反：守卫里要用 store
    setupPinia({ app, initialState })
    setupRouterGuards({ router, isClient })
    if (isClient)
      setupRequestAuth(router)
  },
)
