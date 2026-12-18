<script setup>
import { computed, shallowRef, watch } from 'vue'
import { getDietPlanApi } from '~/apis/diet-plan'
import { meals } from '../recommend/recommend-options'

const props = defineProps({ row: { type: Object, required: true } })
const detail = shallowRef(null)
const failed = shallowRef(false)
const groups = computed(() => {
  const labels = { ...meals, snack: '加餐' }
  const grouped = new Map(Object.keys(labels).map(key => [key, []]))
  for (const item of detail.value?.items ?? []) {
    const key = item.mealType || '其他'
    if (!grouped.has(key))
      grouped.set(key, [])
    grouped.get(key).push(item)
  }
  return Array.from(grouped, ([key, items]) => ({ label: labels[key] ?? key, items })).filter(group => group.items.length)
})

watch(() => props.row.id, async (id, _, onCleanup) => {
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  failed.value = false
  detail.value = null
  try {
    const plan = await getDietPlanApi(id, controller.signal)
    if (!controller.signal.aborted)
      detail.value = plan
  }
  catch {
    if (!controller.signal.aborted)
      failed.value = true
  }
}, { immediate: true })
</script>

<template>
  <div class="grid gap-4 border-t border-[var(--ep-border-color-lighter)] border-t-solid px-5 py-4 text-sm leading-6 sm:grid-cols-3">
    <span v-if="failed" role="alert">清单详情加载失败</span>
    <ElSkeleton v-else-if="!detail" class="col-span-full" animated :rows="2" />
    <template v-else>
      <div v-for="group in groups" :key="group.label" class="min-w-0 break-words">
        <strong>{{ group.label }}</strong>
        <div v-for="item in group.items" :key="item.id">
          {{ item.foodName || '—' }} · {{ item.amount ?? '—' }} {{ item.unit }}
          <span v-if="item.calories != null">（{{ item.calories }} kcal）</span>
        </div>
      </div>
      <div v-if="!groups.length" class="col-span-full">
        暂无清单明细
      </div>
      <div class="col-span-full rounded-lg bg-[var(--ep-color-primary-light-9)] px-3 py-2">
        总热量 {{ detail.totalCalories ?? '—' }} kcal · 蛋白质 {{ detail.totalProtein ?? '—' }} g · 脂肪 {{ detail.totalFat ?? '—' }} g · 碳水 {{ detail.totalCarbohydrate ?? '—' }} g
      </div>
    </template>
  </div>
  <div v-if="detail" class="px-4 pb-4 text-xs text-[var(--ep-text-color-secondary)]">
    用户名：{{ detail.username || '—' }} · 创建时间：{{ detail.createTime || '—' }}
  </div>
</template>
