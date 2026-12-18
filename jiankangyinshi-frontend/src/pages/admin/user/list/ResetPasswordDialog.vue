<script setup>
import { ElMessage } from 'element-plus'
import { reactive, shallowRef, useTemplateRef } from 'vue'
import { resetUserPasswordApi } from '~/apis/user'

const user = defineModel({ type: Object, default: null })
const form = reactive({ currentPwd: '', newPwd: '' })
const formRef = useTemplateRef('formRef')
const saving = shallowRef(false)
const rules = {
  currentPwd: [{ required: true, whitespace: true, message: '请输入当前密码', trigger: 'blur' }],
  newPwd: [{ required: true, whitespace: true, message: '请输入新密码', trigger: 'blur' }],
}

function close() {
  if (saving.value)
    return

  user.value = null
  form.currentPwd = ''
  form.newPwd = ''
}

async function save() {
  if (saving.value || !user.value || !formRef.value)
    return

  const { id } = user.value
  saving.value = true
  try {
    const valid = await formRef.value.validate().catch(() => false)
    if (!valid)
      return

    const { currentPwd, newPwd } = form
    await resetUserPasswordApi(id, { currentPwd, newPwd })
  }
  catch {
    // The request interceptor displays the error and the form stays open for retry.
    return
  }
  finally {
    saving.value = false
  }

  ElMessage.success('密码重置成功')
  close()
}
</script>

<template>
  <ElDialog
    :model-value="Boolean(user)"
    :title="user ? `重置「${user.username}」的密码` : '重置密码'"
    width="min(460px, calc(100% - 32px))"
    append-to-body
    destroy-on-close
    :close-on-click-modal="false"
    :close-on-press-escape="!saving"
    :show-close="!saving"
    @update:model-value="close"
  >
    <ElForm
      id="reset-password-form"
      ref="formRef"
      :model="form"
      :rules="rules"
      :disabled="saving"
      label-width="80px"
      @submit.prevent="save"
    >
      <ElFormItem label="当前密码" prop="currentPwd">
        <ElInput v-model="form.currentPwd" type="password" show-password placeholder="请输入该用户的当前密码" autocomplete="current-password" />
      </ElFormItem>
      <ElFormItem label="新密码" prop="newPwd">
        <ElInput v-model="form.newPwd" type="password" show-password placeholder="请输入新密码" autocomplete="new-password" />
      </ElFormItem>
    </ElForm>
    <template #footer>
      <ElButton :disabled="saving" @click="close">
        取消
      </ElButton>
      <ElButton type="primary" native-type="submit" form="reset-password-form" :loading="saving">
        重置密码
      </ElButton>
    </template>
  </ElDialog>
</template>
