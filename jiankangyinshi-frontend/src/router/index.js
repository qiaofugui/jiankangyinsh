import { useAuthStore } from '~/stores/auth'

/** @type {import('vue-router').RouteRecordRaw[]} */
export const routes = [
  {
    path: '/',
    name: 'root',
    redirect: () => useAuthStore().homePath,
  },
  {
    path: '/login',
    name: 'login',
    component: () => import('~/pages/login/index.vue'),
    meta: { title: '登录' },
  },
  {
    path: '/admin',
    name: 'admin',
    component: () => import('~/components/layouts/admin/AdminLayout.vue'),
  },
  {
    path: '/user',
    name: 'user',
    component: () => import('~/components/layouts/user/UserLayout.vue'),
    children: [
      {
        path: 'profile',
        name: 'user-profile',
        component: () => import('~/pages/user/profile/index.vue'),
        meta: { title: '个人中心' },
      },
    ],
  },
  {
    path: '/:pathMatch(.*)*',
    name: 'not-found',
    component: () => import('~/pages/404/index.vue'),
    meta: { title: '页面不存在' },
  },
]
