<script setup>
import { useRouter } from 'vue-router'
import { useAuthStore } from '~/stores/auth'

defineOptions({ name: 'NotFound' })

const router = useRouter()
const authStore = useAuthStore()

const btnBase = 'px-6 py-2 text-sm tracking-wide rounded-full cursor-pointer transition-all duration-200 animate-rise'
const btnPrimary = `${btnBase} border-none text-white bg-gradient-to-r from-#1c7a4a to-#14532d shadow-lg shadow-#1c7a4a/40 hover:-translate-y-0.5 hover:shadow-xl hover:shadow-#1c7a4a/50`
const btnGhost = `${btnBase} border border-#c9d6d2 border-solid text-#5a6b67 bg-white/60 hover:bg-white hover:border-#1c7a4a hover:text-#1c7a4a`

function goHome() {
  router.replace(authStore.homePath || '/login')
}

function goBack() {
  if (window.history.length > 1)
    router.back()
  else
    goHome()
}
</script>

<template>
  <div class="relative h-screen min-h-120 flex items-center justify-center overflow-hidden from-#f7faf9 via-#eef4f2 to-#e9f0ee bg-gradient-to-br text-#1f2d2a">
    <div class="pointer-events-none absolute h-105 w-105 rounded-full bg-[radial-gradient(circle,#1c7a4a4d_0%,transparent_70%)] opacity-60 blur-3xl -right-20 -top-30" />
    <div class="pointer-events-none absolute h-130 w-130 rounded-full bg-[radial-gradient(circle,#16653438_0%,transparent_70%)] opacity-60 blur-3xl -bottom-45 -left-30" />

    <main class="relative z-1 px-6 text-center">
      <p class="animate-rise m-0 from-#1c7a4a to-#14532d bg-gradient-to-r bg-clip-text text-[clamp(96px,22vw,180px)] text-transparent font-extralight leading-none tracking-widest">
        404
      </p>
      <h1 class="animate-rise mb-0 mt-2 animate-delay-100 text-2xl font-medium tracking-[0.2em]">
        页面走丢了
      </h1>
      <p class="animate-rise mb-0 mt-4 animate-delay-200 text-sm text-#7a8a86 tracking-wide">
        您访问的页面不存在，可能已被删除或地址有误。
      </p>

      <div class="animate-rise mt-8 flex animate-delay-300 justify-center gap-4">
        <button :class="btnPrimary" @click="goHome">
          返回首页
        </button>
        <button :class="btnGhost" @click="goBack">
          返回上一页
        </button>
      </div>
    </main>
  </div>
</template>

<style scoped>
@keyframes rise {
  from {
    opacity: 0;
    transform: translateY(18px);
  }

  to {
    opacity: 1;
    transform: none;
  }
}

.animate-rise {
  animation: rise 0.6s cubic-bezier(0.22, 0.61, 0.36, 1) both;
}

.animate-delay-100 {
  animation-delay: 0.1s;
}

.animate-delay-200 {
  animation-delay: 0.2s;
}

.animate-delay-300 {
  animation-delay: 0.3s;
}
</style>
