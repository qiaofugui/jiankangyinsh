<script setup>
import { ElMessage } from 'element-plus'
import { computed, reactive, shallowRef, useTemplateRef, watch } from 'vue'
import { addUserApi, updateUserApi } from '~/apis/user'

const props = defineProps({
  user: { type: Object, default: null },
  genderNames: { type: Map, required: true },
  roleNames: { type: Map, required: true },
  statuses: { type: Map, required: true },
})

const emit = defineEmits(['saved'])
const visible = defineModel({ type: Boolean, required: true })

const defaults = {
  username: '',
  nickname: '',
  phone: '',
  email: '',
  gender: 1,
  roleKey: 'USER',
  status: 0,
}
const form = reactive({ ...defaults })
const formRef = useTemplateRef('formRef')
const saving = shallowRef(false)
const currentRole = computed(() => props.user?.roles[0] ?? '')

const rules = {
  username: [{ required: true, whitespace: true, message: '请输入用户名', trigger: 'blur' }],
  nickname: [{ required: true, whitespace: true, message: '请输入昵称', trigger: 'blur' }],
  email: [{ type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' }],
  roleKey: [{ required: true, message: '请选择角色', trigger: 'change' }],
}

watch(visible, (open) => {
  if (!open)
    return

  const { user } = props
  Object.assign(form, user
    ? {
        username: user.username,
        nickname: user.nickname ?? '',
        phone: user.phone ?? '',
        email: user.email ?? '',
        gender: user.gender ?? 0,
        roleKey: currentRole.value,
        status: user.status,
      }
    : defaults)
})

async function save() {
  if (saving.value || !formRef.value)
    return

  saving.value = true

  try {
    const valid = await formRef.value.validate().catch(() => false)
    if (!valid)
      return

    const { user } = props
    const { username, nickname, phone, email, gender, roleKey, status } = form
    const userData = { username, nickname, phone: phone || null, email: email || null, gender, status }

    if (user) {
      // Send empty strings for cleared fields so the update persists them.
      await updateUserApi({ user: { ...userData, id: user.id, phone, email }, roleKey })
    }
    else {
      await addUserApi({ user: userData, roleKey })
    }

    visible.value = false
    ElMessage.success(user ? '用户编辑成功' : '用户新增成功')
    emit('saved')
  }
  catch {
    // The request interceptor displays the error and the form stays open for retry.
  }
  finally {
    saving.value = false
  }
}
</script>

<template>
  <ElDialog
    v-model="visible"
    :title="user ? '编辑用户' : '新增用户'"
    width="min(640px, calc(100% - 32px))"
    append-to-body
    destroy-on-close
    :close-on-click-modal="false"
    :close-on-press-escape="!saving"
    :show-close="!saving"
  >
    <ElForm
      id="user-form"
      ref="formRef"
      :model="form"
      :rules="rules"
      :disabled="saving"
      label-width="72px"
      class="grid grid-cols-1 gap-x-4 sm:grid-cols-2"
      scroll-to-error
      @submit.prevent="save"
    >
      <ElFormItem label="用户名" prop="username">
        <ElInput v-model.trim="form.username" :disabled="Boolean(user)" placeholder="请输入用户名" maxlength="50" />
      </ElFormItem>
      <ElFormItem label="昵称" prop="nickname">
        <ElInput v-model.trim="form.nickname" placeholder="请输入昵称" maxlength="50" />
      </ElFormItem>
      <ElFormItem label="手机号" prop="phone">
        <ElInput v-model.trim="form.phone" type="tel" placeholder="请输入手机号" maxlength="20" />
      </ElFormItem>
      <ElFormItem label="邮箱" prop="email">
        <ElInput v-model.trim="form.email" inputmode="email" placeholder="请输入邮箱" maxlength="100" />
      </ElFormItem>
      <ElFormItem label="性别" prop="gender">
        <ElRadioGroup v-model="form.gender">
          <ElRadio v-if="user" :value="0">
            未知
          </ElRadio>
          <ElRadio v-for="[value, label] in genderNames" :key="value" :value="value">
            {{ label }}
          </ElRadio>
        </ElRadioGroup>
      </ElFormItem>
      <ElFormItem label="状态" prop="status">
        <ElRadioGroup v-model="form.status">
          <ElRadio v-for="[value, status] in statuses" :key="value" :value="value">
            {{ status.label }}
          </ElRadio>
        </ElRadioGroup>
      </ElFormItem>
      <ElFormItem label="角色" prop="roleKey">
        <ElSelect v-model="form.roleKey" placeholder="请选择角色">
          <ElOption v-if="currentRole && !roleNames.has(currentRole)" :label="currentRole" :value="currentRole" />
          <ElOption v-for="[value, label] in roleNames" :key="value" :label="label" :value="value" />
        </ElSelect>
      </ElFormItem>
    </ElForm>
    <template #footer>
      <ElButton :disabled="saving" @click="visible = false">
        取消
      </ElButton>
      <ElButton type="primary" native-type="submit" form="user-form" :loading="saving">
        保存
      </ElButton>
    </template>
  </ElDialog>
</template>
