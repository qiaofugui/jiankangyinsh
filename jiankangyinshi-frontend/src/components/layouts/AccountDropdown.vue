<script setup>
import { ArrowDown } from '@element-plus/icons-vue'
import { computed } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '~/stores/auth'

const auth = useAuthStore()
const router = useRouter()

const profile = computed(() => auth.currentUser?.userInfo)
const nickname = computed(() => profile.value?.nickname?.trim() || profile.value?.username || auth.currentUser?.username || '用户')

async function handleCommand(command) {
  if (command === 'profile') {
    await router.push('/user/profile')
    return
  }
  auth.logout()
  await router.replace({ name: 'login' })
}
</script>

<template>
  <el-dropdown v-if="auth.isLoggedIn" :trigger="['click']" placement="bottom-end" @command="handleCommand">
    <button
      type="button"
      class="[font:inherit] min-h-11 inline-flex cursor-pointer items-center gap-2 border-0 rounded-[var(--ep-border-radius-base)] bg-transparent px-2 py-0 text-[var(--ep-text-color-primary)] hover:bg-[var(--ep-fill-color-light)] focus-visible:(outline-2 outline-[var(--ep-color-primary)] outline-offset-[-2px] outline-solid)"
      :title="nickname"
      :aria-label="`${nickname}的账户菜单`"
    >
      <el-avatar :size="32" :src="profile?.avatar || undefined" alt="" aria-hidden="true">
        {{ Array.from(nickname)[0] }}
      </el-avatar>
      <span class="max-w-[clamp(64px,16vw,160px)] truncate text-sm">{{ nickname }}</span>
      <el-icon aria-hidden="true">
        <ArrowDown />
      </el-icon>
    </button>

    <template #dropdown>
      <el-dropdown-menu>
        <el-dropdown-item v-if="auth.area === 'user'" command="profile">
          个人中心
        </el-dropdown-item>
        <el-dropdown-item command="logout">
          退出登录
        </el-dropdown-item>
      </el-dropdown-menu>
    </template>
  </el-dropdown>
</template>
