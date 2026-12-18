<script setup>
import { Edit, Notebook, RefreshRight } from '@element-plus/icons-vue'
import { computed } from 'vue'
import { formatNutrient } from '../list/food-fields'
import { ingredientUnits, mealTypes, recipeStatuses } from './recipe-options'
import { useRecipeDetail } from './useRecipeDetail'

const props = defineProps({ browseOnly: Boolean, recipe: { type: Object, default: null } })
const emit = defineEmits(['edit'])
const visible = defineModel({ type: Boolean, required: true })
const { detail, loading, failed, retry } = useRecipeDetail(visible, () => props.recipe?.id)

const mealNames = new Map(mealTypes.map(meal => [meal.value, meal.label]))
const unitNames = new Map(ingredientUnits.map(unit => [unit.value, unit.label]))
const status = computed(() => recipeStatuses.get(detail.value?.status))
const ingredients = computed(() => (detail.value?.items ?? []).map((item, index) => ({
  ...item,
  rowKey: item.id ?? index,
  name: item.foodName || `食材 ${item.foodId}`,
  unitLabel: unitNames.get(item.unit) || item.unit || '—',
})))
const times = computed(() => [
  { label: '创建时间', value: detail.value?.createTime?.replace('T', ' ').slice(0, 19) || '—' },
  { label: '更新时间', value: detail.value?.updateTime?.replace('T', ' ').slice(0, 19) || '—' },
])
const descriptions = [
  { key: 'cookingSteps', label: '烹饪步骤' },
  { key: 'description', label: '食谱描述' },
]
</script>

<template>
  <ElDialog
    v-model="visible"
    title="食谱详情"
    width="min(800px, calc(100% - 32px))"
    top="5vh"
    append-to-body
    destroy-on-close
  >
    <div v-loading="loading" class="max-h-[68vh] min-h-48 overflow-y-auto px-1" :aria-busy="loading" element-loading-text="正在加载食谱详情">
      <div v-if="failed" class="grid min-h-48 content-center justify-items-center gap-3">
        <p class="m-0" role="alert">
          食谱详情加载失败
        </p>
        <ElButton :icon="RefreshRight" @click="retry">
          重试
        </ElButton>
      </div>
      <article v-else-if="detail" class="grid min-w-0 gap-5">
        <div class="flex items-center gap-4">
          <ElImage
            v-if="detail.image"
            :src="detail.image"
            :preview-src-list="[detail.image]"
            :alt="detail.recipeName"
            fit="cover"
            class="h-24 w-24 flex-none rounded-xl bg-[var(--ep-fill-color-light)]"
            preview-teleported
          >
            <template #error>
              <span class="grid h-full place-items-center text-xs text-[var(--ep-text-color-secondary)]">图片加载失败</span>
            </template>
          </ElImage>
          <span v-else class="grid h-24 w-24 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
            <ElIcon :size="36"><Notebook /></ElIcon>
          </span>
          <div class="grid min-w-0 gap-3">
            <h2 class="m-0 break-words text-xl text-[var(--ep-text-color-primary)] leading-snug">
              {{ detail.recipeName }}
            </h2>
            <div class="flex flex-wrap items-center gap-2 text-sm text-[var(--ep-text-color-regular)]">
              <span>{{ mealNames.get(detail.mealType) || '未设置餐次' }}</span>
              <ElTag v-if="status" :type="status.type" effect="light" round>
                {{ status.label }}
              </ElTag>
            </div>
          </div>
        </div>

        <dl class="grid grid-cols-1 m-0 gap-3 sm:grid-cols-2">
          <div class="min-w-0 rounded-lg bg-[var(--ep-fill-color-light)] p-3">
            <dt class="text-xs text-[var(--ep-text-color-regular)]">
              总热量（kcal）
            </dt>
            <dd class="m-0 mt-2 break-words text-xl text-[var(--ep-color-primary)] font-semibold tabular-nums">
              {{ formatNutrient(detail.totalCalories) }}
            </dd>
          </div>
          <div class="min-w-0 rounded-lg bg-[var(--ep-fill-color-light)] p-3">
            <dt class="text-xs text-[var(--ep-text-color-regular)]">
              适合人群
            </dt>
            <dd class="m-0 mt-2 break-words text-sm text-[var(--ep-text-color-primary)] leading-6">
              {{ detail.suitableCrowd || '未填写' }}
            </dd>
          </div>
        </dl>

        <section class="min-w-0" aria-label="食材清单">
          <h3 class="mb-3 mt-0 text-sm text-[var(--ep-text-color-primary)] font-semibold">
            食材清单
          </h3>
          <ElTable :data="ingredients" row-key="rowKey" aria-label="食谱食材清单" class="w-full" stripe>
            <ElTableColumn prop="name" label="食材" min-width="200" show-overflow-tooltip />
            <ElTableColumn label="数量" min-width="110" align="right">
              <template #default="{ row }">
                <span class="tabular-nums">{{ formatNutrient(row.amount) }}</span>
              </template>
            </ElTableColumn>
            <ElTableColumn prop="unitLabel" label="单位" min-width="120" align="center" />
            <template #empty>
              <span role="status">暂无食材清单</span>
            </template>
          </ElTable>
        </section>

        <dl class="grid m-0 gap-5">
          <div v-for="field in descriptions" :key="field.key" class="grid gap-1.5">
            <dt class="text-sm text-[var(--ep-text-color-primary)] font-semibold">
              {{ field.label }}
            </dt>
            <dd class="m-0 whitespace-pre-wrap break-words text-sm text-[var(--ep-text-color-regular)] leading-6">
              {{ detail[field.key] || '未填写' }}
            </dd>
          </div>
        </dl>

        <dl class="grid grid-cols-1 m-0 gap-3 border-t border-[var(--ep-border-color-lighter)] border-t-solid pt-4 sm:grid-cols-2">
          <div v-for="time in times" :key="time.label" class="grid gap-1.5">
            <dt class="text-xs text-[var(--ep-text-color-regular)]">
              {{ time.label }}
            </dt>
            <dd class="m-0 text-sm text-[var(--ep-text-color-regular)] tabular-nums">
              {{ time.value }}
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
        编辑食谱
      </ElButton>
    </template>
  </ElDialog>
</template>
