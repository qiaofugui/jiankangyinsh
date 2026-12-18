<script setup>
import { Food, Upload } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { onBeforeUnmount } from 'vue'
import { uploadFileApi } from '~/apis/common'

defineProps({ disabled: Boolean, alt: { type: String, default: '食材图片预览' } })

const image = defineModel({ type: String, required: true })
const uploading = defineModel('uploading', { type: Boolean, default: false })
let controller

function beforeUpload(file) {
  if (!['image/jpeg', 'image/png', 'image/webp', 'image/gif'].includes(file.type)) {
    ElMessage.error('请上传 JPG、PNG、WEBP 或 GIF 图片')
    return false
  }
  if (file.size > 1024 * 1024) {
    ElMessage.error('图片大小不能超过 1 MB')
    return false
  }
  return true
}

async function upload({ file }) {
  controller?.abort()
  controller = new AbortController()
  const { signal } = controller
  uploading.value = true

  try {
    const url = await uploadFileApi(file, signal)
    if (signal.aborted)
      return
    if (typeof url !== 'string' || !url.trim()) {
      ElMessage.error('上传响应缺少图片地址，请重试')
      throw new Error('上传响应缺少图片地址')
    }
    image.value = url.trim().replace(/^\.\/uploads\//, '/uploads/')
    ElMessage.success('图片上传成功')
  }
  finally {
    if (!signal.aborted)
      uploading.value = false
  }
}

onBeforeUnmount(() => controller?.abort())
</script>

<template>
  <div class="w-full flex flex-wrap items-center gap-4">
    <ElImage
      v-if="image"
      :src="image"
      :preview-src-list="[image]"
      fit="cover"
      :alt="alt"
      class="h-22 w-22 flex-none rounded-lg bg-[var(--ep-fill-color-light)]"
      preview-teleported
    >
      <template #error>
        <span class="grid h-full place-items-center text-xs text-[var(--ep-text-color-secondary)]">图片加载失败</span>
      </template>
    </ElImage>
    <span v-else class="grid h-22 w-22 flex-none place-items-center rounded-lg bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
      <ElIcon :size="30"><Food /></ElIcon>
    </span>
    <div class="grid min-w-0 gap-2">
      <div class="flex flex-wrap items-center gap-3">
        <ElUpload
          action="/api/common/upload"
          accept="image/jpeg,image/png,image/webp,image/gif"
          :show-file-list="false"
          :disabled="disabled || uploading"
          :before-upload="beforeUpload"
          :http-request="upload"
        >
          <ElButton :icon="Upload" :loading="uploading" :disabled="disabled">
            {{ uploading ? '正在上传' : image ? '更换图片' : '上传图片' }}
          </ElButton>
        </ElUpload>
        <ElButton v-if="image" type="danger" link class="m-0!" :disabled="disabled || uploading" @click="image = ''">
          移除图片
        </ElButton>
      </div>
      <p class="m-0 text-xs text-[var(--ep-text-color-regular)] leading-5">
        支持 JPG、PNG、WEBP、GIF，大小不超过 1 MB
      </p>
    </div>
  </div>
</template>
