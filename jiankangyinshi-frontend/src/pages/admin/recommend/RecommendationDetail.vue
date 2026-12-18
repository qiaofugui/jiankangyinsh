<script setup>
import { feedbackLabels, meals } from './recommend-options'

defineProps({ row: { type: Object, required: true } })
</script>

<template>
  <div class="grid gap-4 border-t border-[var(--ep-border-color-lighter)] border-t-solid px-5 py-4 text-sm leading-6 sm:grid-cols-3">
    <template v-if="row.plan && Object.keys(meals).some(key => row.plan[key])">
      <div v-for="(label, key) in meals" :key="key" class="min-w-0 break-words">
        <strong>{{ label }} · {{ row.plan[key]?.name || '—' }}</strong>
        <span v-if="row.plan[key]?.calories != null">（{{ row.plan[key].calories }} kcal）</span>
        <div v-if="Array.isArray(row.plan[key]?.foods)">
          {{ row.plan[key].foods.join('、') }}
        </div>
        <div>{{ row.plan[key]?.description }}</div>
      </div>
      <div v-if="row.plan.nutritionAdvice" class="col-span-full rounded-lg bg-[var(--ep-color-primary-light-9)] px-3 py-2">
        营养建议：{{ row.plan.nutritionAdvice }}
      </div>
    </template>
    <div v-else class="col-span-full whitespace-pre-wrap break-words">
      {{ row.content || '暂无推荐内容' }}
    </div>
  </div>
  <div class="px-4 pb-4 text-xs text-[var(--ep-text-color-secondary)]">
    <div class="mb-2 text-sm text-[var(--ep-text-color-regular)]">
      用户反馈：{{ feedbackLabels.get(row.feedback) || row.feedback || '暂无反馈' }}
    </div>
    用户名：{{ row.username || '—' }} · 创建时间：{{ row.createTime || '—' }}
  </div>
</template>
