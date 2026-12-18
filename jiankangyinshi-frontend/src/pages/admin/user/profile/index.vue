<script setup>
import { Message, Phone } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, onMounted, onUnmounted, reactive, ref, useTemplateRef } from 'vue'
import { updateProfileApi } from '~/apis/auth'
import { getUserOverviewApi } from '~/apis/dashboard'
import { resetUserPasswordApi } from '~/apis/user'
import { useAuthStore } from '~/stores/auth'

const auth = useAuthStore()
const user = computed(() => auth.currentUser?.userInfo ?? {})
const tab = ref('info')
const form = reactive({ nickname: user.value.nickname ?? '', phone: user.value.phone ?? '', email: user.value.email ?? '', gender: user.value.gender ?? 0 })
const passwords = reactive({ currentPwd: '', newPwd: '', confirm: '' })
const infoRef = useTemplateRef('infoRef')
const passwordRef = useTemplateRef('passwordRef')
const saving = ref(false)
const rules = {
  nickname: [{ required: true, whitespace: true, message: '请输入昵称', trigger: 'blur' }],
  email: [{ type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' }],
}
const passwordRules = {
  currentPwd: [{ required: true, whitespace: true, message: '请输入当前密码', trigger: 'blur' }],
  newPwd: [{ required: true, whitespace: true, message: '请输入新密码', trigger: 'blur' }],
  confirm: [{ validator: (_, value, done) => done(value && value === passwords.newPwd ? undefined : new Error('请再次输入一致的新密码')), trigger: 'blur' }],
}
const controller = new AbortController()
const recommendationCount = ref(null)
onMounted(async () => {
  try {
    recommendationCount.value = (await getUserOverviewApi(controller.signal)).recommendCount
  }
  catch { /* Request errors are displayed by the interceptor. */ }
})
onUnmounted(() => controller.abort())

async function save() {
  if (saving.value)
    return
  const editingInfo = tab.value === 'info'
  const target = user.value
  saving.value = true
  try {
    const valid = await (editingInfo ? infoRef.value : passwordRef.value).validate().catch(() => false)
    if (!valid)
      return
    if (editingInfo) {
      const data = { ...form, avatar: target.avatar }
      await updateProfileApi(data)
      Object.assign(target, data)
      ElMessage.success('个人资料已保存')
    }
    else {
      await resetUserPasswordApi(target.id, { currentPwd: passwords.currentPwd, newPwd: passwords.newPwd })
      passwordRef.value?.resetFields()
      ElMessage.success('密码修改成功')
    }
  }
  catch { /* Keep the form available for retry. */ }
  finally { saving.value = false }
}
</script>

<template>
  <main class="grid items-start gap-5 p-4 lg:grid-cols-[minmax(240px,1fr)_2fr]">
    <aside class="panel overflow-hidden">
      <div class="cover h-20" />
      <div class="relative mt-[-44px] text-center">
        <ElAvatar :size="88" :src="user.avatar || undefined" class="border-4 border-white border-solid text-2xl">
          {{ (user.nickname || user.username)?.slice(0, 1) }}
        </ElAvatar>
        <h1 class="mb-1 mt-4 text-xl">
          {{ user.nickname || user.username }}
        </h1>
        <p class="mb-2 mt-0 text-sm text-[var(--ep-text-color-secondary)]">
          @{{ user.username }}
        </p>
        <ElTag v-for="role in user.roles" :key="role" type="warning" effect="plain" size="small">
          {{ { ADMIN: '管理员', USER: '普通用户' }[role.toUpperCase()] ?? role }}
        </ElTag>
      </div>
      <dl class="grid gap-4 px-5 py-4">
        <div v-for="[label, value, icon] in [['手机号', user.phone, Phone], ['邮箱', user.email, Message]]" :key="label" class="flex items-center gap-3">
          <ElIcon class="rounded-lg bg-[var(--ep-fill-color-light)] p-3">
            <component :is="icon" />
          </ElIcon>
          <div>
            <dt class="text-xs text-[var(--ep-text-color-secondary)]">
              {{ label }}
            </dt><dd class="m-0 mt-1 break-all">
              {{ value || '未设置' }}
            </dd>
          </div>
        </div>
      </dl>
      <dl class="grid grid-cols-3 m-0 bg-[var(--ep-fill-color-lighter)] py-5 text-center">
        <div v-for="[label, count] in [['饮食清单', null], ['收藏食谱', null], ['推荐记录', recommendationCount]]" :key="label" class="flex flex-col-reverse gap-2">
          <dt class="text-xs text-[var(--ep-text-color-secondary)]">
            {{ label }}
          </dt><dd class="m-0 text-lg font-semibold" :title="count == null ? '暂无统计数据' : undefined">
            {{ count ?? '—' }}
          </dd>
        </div>
      </dl>
    </aside>
    <section class="min-w-0">
      <ElTabs v-model="tab">
        <ElTabPane label="基本信息" name="info" :disabled="saving" /><ElTabPane label="修改密码" name="password" :disabled="saving" />
      </ElTabs>
      <div class="panel p-5 md:p-7">
        <template v-if="tab === 'info'">
          <h2 class="m-0 text-lg">
            个人资料
          </h2>
          <p class="mb-6 mt-2 text-sm text-[var(--ep-text-color-secondary)]">
            更新您的基本信息
          </p>
          <ElForm ref="infoRef" :model="form" :rules="rules" label-width="68px" :disabled="saving" class="grid gap-x-5 xl:grid-cols-2" @submit.prevent="save">
            <ElFormItem label="昵称" prop="nickname">
              <ElInput v-model.trim="form.nickname" maxlength="50" />
            </ElFormItem>
            <ElFormItem label="性别">
              <ElRadioGroup v-model="form.gender">
                <ElRadio :value="1">
                  男
                </ElRadio><ElRadio :value="2">
                  女
                </ElRadio><ElRadio :value="0">
                  未知
                </ElRadio>
              </ElRadioGroup>
            </ElFormItem>
            <ElFormItem label="手机号" prop="phone">
              <ElInput v-model.trim="form.phone" type="tel" maxlength="20" />
            </ElFormItem>
            <ElFormItem label="邮箱" prop="email">
              <ElInput v-model.trim="form.email" maxlength="100" />
            </ElFormItem>
            <ElFormItem>
              <ElButton type="primary" native-type="submit" :loading="saving">
                保存修改
              </ElButton>
            </ElFormItem>
          </ElForm>
        </template>
        <template v-else>
          <h2 class="mb-6 mt-0 text-lg">
            修改密码
          </h2>
          <ElForm ref="passwordRef" :model="passwords" :rules="passwordRules" label-width="84px" class="max-w-md" :disabled="saving" @submit.prevent="save">
            <ElFormItem label="当前密码" prop="currentPwd">
              <ElInput v-model="passwords.currentPwd" type="password" show-password autocomplete="current-password" />
            </ElFormItem>
            <ElFormItem label="新密码" prop="newPwd">
              <ElInput v-model="passwords.newPwd" type="password" show-password autocomplete="new-password" />
            </ElFormItem>
            <ElFormItem label="确认新密码" prop="confirm">
              <ElInput v-model="passwords.confirm" type="password" show-password autocomplete="new-password" />
            </ElFormItem>
            <ElFormItem>
              <ElButton type="primary" native-type="submit" :loading="saving">
                修改密码
              </ElButton>
            </ElFormItem>
          </ElForm>
        </template>
      </div>
    </section>
  </main>
</template>

<style scoped>
.panel {
  background: var(--ep-bg-color);
  border: 1px solid var(--ep-border-color-light);
  border-radius: 12px;
}
.cover {
  background:
    repeating-linear-gradient(135deg, transparent 0 14px, #ffffff08 14px 24px),
    linear-gradient(115deg, #172b19, #355730);
}
</style>
