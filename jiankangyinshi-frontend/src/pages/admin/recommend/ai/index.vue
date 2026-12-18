<script setup>
import { Check, Document, InfoFilled, MagicStick, Moon, RefreshRight, Star, StarFilled, Sunny, Sunrise } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, onBeforeUnmount, onMounted, ref, shallowRef } from 'vue'
import { generateDietPlanApi } from '~/apis/diet-plan'
import { generateCustomRecommendationApi, generateRecommendationApi, getTodayRecommendationApi, submitRecommendationFeedbackApi } from '~/apis/recommend-record'
import { feedbackLabels, meals } from '../recommend-options'

const mealStyles = {
  breakfast: { icon: Sunrise, color: 'var(--ep-color-warning)' },
  lunch: { icon: Sunny, color: 'var(--ep-color-success)' },
  dinner: { icon: Moon, color: 'var(--ep-color-primary)' },
}
const feedbackIcons = { like: StarFilled, dislike: Star, adopted: Check }
const record = shallowRef(null)
const pending = ref('')
const userRequest = ref('')
const controller = new AbortController()
const plan = computed(() => {
  try {
    const content = JSON.parse(record.value?.content ?? 'null')
    return Object.keys(meals).some(key => content?.[key]?.name) ? content : null
  }
  catch {
    return null
  }
})

async function loadPlan(action) {
  if (pending.value)
    return
  const text = userRequest.value.trim()
  if (action === 'custom' && !text) {
    ElMessage.warning('请填写饮食需求')
    return
  }
  pending.value = action
  try {
    const { signal } = controller
    let nextRecord
    if (action === 'custom')
      nextRecord = await generateCustomRecommendationApi(text, signal)
    else if (action === 'generate')
      nextRecord = await generateRecommendationApi(signal)
    else
      nextRecord = await getTodayRecommendationApi(signal)
    record.value = nextRecord
  }
  catch {
    // 请求错误由拦截器提示，保留当前方案。
  }
  finally {
    pending.value = ''
  }
}

async function generateChecklist() {
  if (pending.value || record.value?.id == null)
    return
  pending.value = 'checklist'
  try {
    await generateDietPlanApi(record.value.id, controller.signal)
    ElMessage.success('生成成功')
  }
  catch {
    // 请求错误由拦截器提示。
  }
  finally {
    pending.value = ''
  }
}

async function saveFeedback(value) {
  if (pending.value || record.value?.id == null)
    return
  pending.value = value
  try {
    await submitRecommendationFeedbackApi(record.value.id, value, controller.signal)
    record.value = { ...record.value, feedback: value }
    ElMessage.success('反馈成功')
  }
  catch {
    // 请求错误由拦截器提示。
  }
  finally {
    pending.value = ''
  }
}

onMounted(() => loadPlan('today'))
onBeforeUnmount(() => controller.abort())
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><MagicStick /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        AI推荐
      </h1>
    </div>

    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-labelledby="today-plan-title">
      <header class="flex flex-wrap items-center justify-between gap-3 p-4">
        <h2 id="today-plan-title" class="m-0 text-lg">
          今日推荐
        </h2>
        <ElButton type="primary" class="h-9! px-3.5!" :icon="RefreshRight" :loading="pending === 'generate'" :disabled="!!pending" @click="loadPlan(record ? 'generate' : 'today')">
          {{ record ? '重新生成' : '获取今日推荐' }}
        </ElButton>
      </header>
      <div class="grid min-w-0 gap-4 px-4 pb-4" :aria-busy="!!pending">
        <ElSkeleton v-if="['today', 'generate', 'custom'].includes(pending)" animated aria-label="正在生成或加载推荐方案">
          <template #template>
            <div class="grid min-w-0 gap-4" aria-hidden="true">
              <div class="grid min-w-0 gap-4 md:grid-cols-3">
                <div v-for="(_, key) in meals" :key="key" class="min-w-0 border border-t-3 border-[var(--ep-border-color-light)] rounded-xl border-solid p-5">
                  <div class="flex items-center gap-3">
                    <ElSkeletonItem variant="circle" class="flex-none h-7! w-7!" />
                    <div class="grid flex-1 gap-2">
                      <ElSkeletonItem class="w-12!" />
                      <ElSkeletonItem class="w-2/3!" />
                    </div>
                  </div>
                  <ElSkeletonItem class="my-5 h-8! w-24!" />
                  <div class="flex gap-2">
                    <ElSkeletonItem v-for="tag in 3" :key="tag" class="h-5! w-10!" />
                  </div>
                  <div class="grid mt-4 gap-2">
                    <ElSkeletonItem /><ElSkeletonItem class="w-3/4!" />
                  </div>
                </div>
              </div>
              <div class="grid items-center gap-4 rounded-xl bg-[var(--ep-fill-color-lighter)] p-5 md:grid-cols-[auto_1fr]">
                <ElSkeletonItem class="h-8! w-40!" /><ElSkeletonItem class="w-4/5!" />
              </div>
              <div class="flex flex-wrap items-center gap-2">
                <ElSkeletonItem class="w-32!" />
                <ElSkeletonItem v-for="button in 4" :key="button" variant="button" class="h-8! w-20! rounded-full!" />
              </div>
            </div>
          </template>
        </ElSkeleton>
        <template v-else-if="plan">
          <div class="grid min-w-0 gap-4 md:grid-cols-3">
            <article v-for="(label, key) in meals" :key="key" class="min-w-0 border border-t-3 border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)] p-5" :style="{ borderTopColor: mealStyles[key].color }">
              <div class="flex items-center gap-3">
                <ElIcon :size="28" :color="mealStyles[key].color" aria-hidden="true">
                  <component :is="mealStyles[key].icon" />
                </ElIcon>
                <div>
                  <h3 class="m-0 text-lg">
                    {{ label }}
                  </h3>
                  <span>{{ plan[key]?.name || '—' }}</span>
                </div>
              </div>
              <p class="my-5">
                <strong class="text-3xl tabular-nums">{{ plan[key]?.calories ?? '—' }}</strong> kcal
              </p>
              <div v-if="Array.isArray(plan[key]?.foods)" class="flex flex-wrap gap-2">
                <ElTag v-for="(food, index) in plan[key].foods" :key="index" effect="plain" size="small">
                  {{ food }}
                </ElTag>
              </div>
              <p class="mb-0 break-words text-sm text-[var(--ep-text-color-regular)] leading-6">
                {{ plan[key]?.description }}
              </p>
            </article>
          </div>
          <section class="grid items-center gap-4 rounded-xl bg-[var(--ep-color-success-light-9)] p-5 md:grid-cols-[auto_1fr]">
            <span>全天总热量 <strong class="text-2xl tabular-nums">{{ plan.totalCalories ?? '—' }}</strong> kcal</span>
            <span v-if="plan.nutritionAdvice" class="text-sm leading-6"><ElIcon aria-hidden="true"><InfoFilled /></ElIcon> {{ plan.nutritionAdvice }}</span>
          </section>
          <section class="flex flex-wrap items-center gap-2 bg-[var(--ep-bg-color)]">
            <span class="mr-2">这个推荐方案怎么样？</span>
            <ElButton v-for="(icon, value) in feedbackIcons" :key="value" :icon="icon" round class="m-0!" :type="record.feedback === value ? 'success' : 'default'" :aria-pressed="record.feedback === value" :disabled="!!pending || record.id == null" :loading="pending === value" @click="saveFeedback(value)">
              {{ feedbackLabels.get(value) }}
            </ElButton>
            <ElButton :icon="Document" type="warning" round class="m-0!" :loading="pending === 'checklist'" :disabled="!!pending || record.id == null" @click="generateChecklist">
              生成清单
            </ElButton>
          </section>
        </template>
        <ElEmpty v-else :description="record ? '推荐内容格式异常，请重新生成' : '暂无可展示的推荐方案'" />
      </div>
    </section>

    <form class="grid min-w-0 gap-4 border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)] p-4" @submit.prevent="loadPlan('custom')">
      <h2 class="m-0 text-lg">
        自定义AI推荐
      </h2>
      <label for="diet-request" class="text-sm">描述你的饮食需求，AI 将为你生成个性化方案</label>
      <ElInput id="diet-request" v-model="userRequest" type="textarea" :rows="3" :maxlength="500" show-word-limit placeholder="例如：今天想吃清淡点，低碳水，不要辣。" />
      <ElButton native-type="submit" type="primary" class="justify-self-end h-9! px-3.5!" :loading="pending === 'custom'" :disabled="!!pending">
        生成推荐
      </ElButton>
    </form>
  </main>
</template>
