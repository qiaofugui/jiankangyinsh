<script setup>
import { Edit, Food, RefreshRight } from '@element-plus/icons-vue'
import { shallowRef, watch } from 'vue'
import { getFoodInfoApi } from '~/apis/food-info'
import { formatNutrient, nutrientFields } from './food-fields'

const props = defineProps({ browseOnly: Boolean, food: { type: Object, default: null } })
const emit = defineEmits(['edit'])
const visible = defineModel({ type: Boolean, required: true })
const detail = shallowRef(null)
const loading = shallowRef(false)
const failed = shallowRef(false)
const loadAttempt = shallowRef(0)
const descriptionFields = [
  { key: 'vitamin', label: '维生素' },
  { key: 'mineral', label: '矿物质' },
  { key: 'cookingMethod', label: '烹饪方法' },
  { key: 'description', label: '食材描述' },
]

watch([visible, () => props.food?.id, loadAttempt], async ([open], _, onCleanup) => {
  if (!open || !props.food)
    return

  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())
  loading.value = true
  failed.value = false
  detail.value = null

  try {
    const food = await getFoodInfoApi(props.food.id, signal)
    if (signal.aborted)
      return
    if (!food || food.id == null || typeof food.foodName !== 'string')
      throw new TypeError('食材详情响应格式异常')
    detail.value = food
  }
  catch {
    if (!signal.aborted)
      failed.value = true
  }
  finally {
    if (!signal.aborted)
      loading.value = false
  }
})
</script>

<template>
  <ElDialog
    v-model="visible"
    title="食材详情"
    width="min(760px, calc(100% - 32px))"
    top="6vh"
    append-to-body
    destroy-on-close
  >
    <div v-loading="loading" class="max-h-[68vh] min-h-48 overflow-y-auto px-1" :aria-busy="loading" element-loading-text="正在加载食材详情">
      <div v-if="failed" class="grid min-h-48 content-center justify-items-center gap-3">
        <p class="m-0" role="alert">
          食材详情加载失败
        </p>
        <ElButton :icon="RefreshRight" @click="loadAttempt++">
          重试
        </ElButton>
      </div>
      <article v-else-if="detail" class="grid gap-5">
        <div class="flex items-center gap-4">
          <ElImage
            v-if="detail.image"
            :src="detail.image"
            :preview-src-list="[detail.image]"
            :alt="detail.foodName"
            fit="cover"
            class="h-24 w-24 flex-none rounded-xl bg-[var(--ep-fill-color-light)]"
            preview-teleported
          >
            <template #error>
              <span class="grid h-full place-items-center text-xs text-[var(--ep-text-color-secondary)]">图片加载失败</span>
            </template>
          </ElImage>
          <span v-else class="grid h-24 w-24 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
            <ElIcon :size="36"><Food /></ElIcon>
          </span>
          <div class="grid min-w-0 gap-2">
            <h2 class="m-0 break-words text-xl text-[var(--ep-text-color-primary)] leading-snug">
              {{ detail.foodName }}
            </h2>
            <p class="m-0 break-words text-sm text-[var(--ep-text-color-regular)]">
              所属分类：{{ detail.categoryName || '—' }}
            </p>
          </div>
        </div>

        <section aria-label="每 100 克营养成分">
          <p class="mb-3 mt-0 text-xs text-[var(--ep-text-color-regular)]">
            营养成分以每 100 克食材计
          </p>
          <dl class="grid grid-cols-2 m-0 gap-3 sm:grid-cols-4">
            <div v-for="field in nutrientFields" :key="field.key" class="min-w-0 rounded-lg bg-[var(--ep-fill-color-light)] p-3">
              <dt class="text-xs text-[var(--ep-text-color-regular)]">
                {{ field.label }}（{{ field.unit }}）
              </dt>
              <dd class="m-0 mt-2 break-words text-xl text-[var(--ep-color-primary)] font-semibold tabular-nums">
                {{ formatNutrient(detail[field.key]) }}
              </dd>
            </div>
          </dl>
        </section>

        <dl class="grid m-0 gap-4">
          <div v-for="field in descriptionFields" :key="field.key" class="grid gap-1.5">
            <dt class="text-sm text-[var(--ep-text-color-primary)] font-semibold">
              {{ field.label }}
            </dt>
            <dd class="m-0 whitespace-pre-wrap break-words text-sm text-[var(--ep-text-color-regular)] leading-6">
              {{ detail[field.key] || '未填写' }}
            </dd>
          </div>
        </dl>
      </article>
    </div>
    <template #footer>
      <ElButton @click="visible = false">
        关闭
      </ElButton>
      <ElButton v-if="!browseOnly" type="primary" :icon="Edit" :disabled="loading || failed || !detail" @click="emit('edit', detail)">
        编辑食材
      </ElButton>
    </template>
  </ElDialog>
</template>
