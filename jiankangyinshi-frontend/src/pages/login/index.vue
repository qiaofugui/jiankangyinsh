<script setup>
import { Lock, User } from '@element-plus/icons-vue'
import { reactive, shallowRef, useTemplateRef } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { loginApi } from '~/apis/auth'
import { useAuthStore } from '~/stores/auth'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const formRef = useTemplateRef('formRef')
const loading = shallowRef(false)

const form = reactive({
  username: '',
  password: '',
})

const rules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
}

async function handleLogin() {
  if (loading.value || !formRef.value)
    return

  loading.value = true
  try {
    const valid = await formRef.value.validate().catch(() => false)
    if (!valid)
      return

    const res = await loginApi({
      username: form.username.trim(),
      password: form.password,
    })

    auth.login(res)

    const redirect = route.query.redirect
    const target = typeof redirect === 'string' && redirect.startsWith('/')
      ? router.resolve(redirect)
      : null
    await router.replace(target?.matched[0]?.name === auth.area ? target.fullPath : auth.homePath)
  }
  catch {
    // The request interceptor displays the error; keep the form available for retry.
  }
  finally {
    loading.value = false
  }
}
</script>

<template>
  <div min-h-screen flex bg-hex-f6f7f5 lt-lg:flex-col>
    <!-- 左侧品牌区 -->
    <aside
      relative flex flex-col justify-between overflow-hidden
      class="brand-panel flex-[1.1] px-16 pb-10 pt-14 text-white lt-lg:(px-8 pb-7 pt-10)"
    >
      <div relative z-1>
        <div flex items-center gap-3>
          <span text-base font-semibold tracking-widest>健康饮食管理</span>
        </div>

        <h1 mt-24 text-5xl font-bold leading-snug tracking-wider lt-lg:mt-10 clamp="text-4xl md:text-5xl lg:text-6xl">
          吃对每一餐
          <br>
          养好每一天
        </h1>
        <p mt-6 max-w-115 text-sm text-white text-opacity-75 leading-loose>
          食材档案 · 食谱推荐 · 健康档案 · 个性化饮食计划，一站式管理你的日常饮食。
        </p>

        <ul class="mt-10 flex flex-col list-none gap-3.5 p-0 text-sm text-white text-opacity-85 lt-lg:hidden">
          <li flex items-center gap-2.5>
            <span class="h-[7px] w-[7px] flex-none rounded-full bg-hex-ffd483" />
            智能 AI 推荐，因人而异的每日菜谱
          </li>
          <li flex items-center gap-2.5>
            <span class="h-[7px] w-[7px] flex-none rounded-full bg-hex-ffd483" />
            食材营养档案，看得见的健康数据
          </li>
          <li flex items-center gap-2.5>
            <span class="h-[7px] w-[7px] flex-none rounded-full bg-hex-ffd483" />
            饮食清单计划，安排得明明白白
          </li>
        </ul>
      </div>

      <div relative z-1 text-xs text-white text-opacity-55 tracking-wide>
        Jiankangyinshi · 让健康饮食成为习惯
      </div>
    </aside>

    <!-- 右侧表单区 -->
    <main class="flex flex-1 items-center justify-center px-8 py-12 lt-lg:(items-start pt-10)">
      <div max-w-100 w-full>
        <div>
          <h2 m-0 text-3xl text-hex-1f2d3d font-bold>
            欢迎回来
          </h2>
          <p mb-7 mt-2 text-sm text-hex-909399>
            登录后继续你的健康饮食之旅
          </p>
        </div>

        <el-form
          ref="formRef"
          :model="form"
          :rules="rules"
          size="large"
          @submit.prevent="handleLogin"
        >
          <el-form-item prop="username">
            <el-input
              v-model="form.username"
              placeholder="用户名"
              :prefix-icon="User"
              clearable
            />
          </el-form-item>

          <el-form-item prop="password">
            <el-input
              v-model="form.password"
              type="password"
              placeholder="密码"
              :prefix-icon="Lock"
              show-password
            />
          </el-form-item>

          <el-button
            type="primary"
            native-type="submit"
            size="large"
            class="w-full !rounded-lg"
            :loading="loading"
          >
            登 录
          </el-button>
        </el-form>
      </div>
    </main>
  </div>
</template>

<style scoped>
/* 渐变 + 高光背景，无法用原生原子类表达，保留 */
.brand-panel {
  background:
    radial-gradient(900px 600px at 85% -10%, rgba(255, 255, 255, 0.18), transparent 55%),
    linear-gradient(160deg, #1c7a4a 0%, #14523a 55%, #0e3d2b 100%);
}

/* 装饰圆环 */
.brand-panel::before,
.brand-panel::after {
  content: '';
  position: absolute;
  border-radius: 50%;
  border: 1px solid rgba(255, 255, 255, 0.14);
  pointer-events: none;
}

.brand-panel::before {
  width: 520px;
  height: 520px;
  right: -160px;
  bottom: -200px;
}

.brand-panel::after {
  width: 300px;
  height: 300px;
  right: -40px;
  bottom: -80px;
}
</style>
