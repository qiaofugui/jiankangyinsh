<script setup>
import { Calendar, DataLine, Odometer, ScaleToOriginal, Sunny } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, onMounted, onUnmounted, reactive, ref } from 'vue'
import { getMyHealthProfileApi, saveMyHealthProfileApi } from '~/apis/health-profile'

const steps = ['基础信息', '身体数据', '饮食偏好']
const activities = {
  sedentary: ['久坐不动（办公室工作）', 1.2],
  light: ['轻度活动（每周1-3次运动）', 1.375],
  moderate: ['中等活动（每周3-5次运动）', 1.55],
  active: ['高度活动（每周6-7次运动）', 1.725],
  very_active: ['极高活动（专业运动员）', 1.9],
}
const numbers = [
  { key: 'age', label: '年龄', precision: 0 },
  { key: 'height', label: '身高（cm）', precision: 1 },
  { key: 'weight', label: '体重（kg）', precision: 1 },
]
const form = reactive({ age: null, gender: null, height: null, weight: null, activityLevel: '', diseaseHistory: '', dietPreference: '', allergens: '', targetCalories: null })
const step = ref(0)
const loading = ref(true)
const failed = ref(false)
const saving = ref(false)
const controller = new AbortController()
const basicValid = computed(() => numbers.every(({ key }) => Number.isFinite(form[key]) && form[key] > 0) && [1, 2].includes(form.gender))
const bmi = computed(() => form.height > 0 && form.weight > 0 ? +(form.weight / (form.height / 100) ** 2).toFixed(2) : null)
const category = computed(() => bmi.value < 18.5 ? '偏瘦' : bmi.value < 24 ? '正常' : bmi.value < 28 ? '偏胖' : '肥胖')
const calories = computed(() => {
  if (!basicValid.value || !activities[form.activityLevel])
    return null
  const base = 10 * form.weight + 6.25 * form.height - 5 * form.age + (form.gender === 2 ? -161 : 5)
  return (base * activities[form.activityLevel][1]).toFixed(2)
})
const metrics = computed(() => [
  [ScaleToOriginal, '身高（cm）', form.height],
  [Odometer, '体重（kg）', form.weight],
  [Calendar, '年龄', form.age],
  [DataLine, '活动量', activities[form.activityLevel]?.[0]],
])
async function load() {
  loading.value = true
  failed.value = false
  try {
    const profile = await getMyHealthProfileApi(controller.signal)
    if (profile) {
      for (const key of Object.keys(form))
        form[key] = profile[key] ?? form[key]
    }
  }
  catch {
    failed.value = true
  }
  finally {
    loading.value = false
  }
}
async function advance() {
  if (saving.value)
    return
  if (!basicValid.value) {
    step.value = 0
    ElMessage.warning('请填写有效的年龄、性别、身高和体重')
    return
  }
  if (step.value > 0 && !activities[form.activityLevel]) {
    step.value = 1
    ElMessage.warning('请选择活动量')
    return
  }
  if (step.value < 2) {
    step.value++
    return
  }
  saving.value = true
  try {
    await saveMyHealthProfileApi({ ...form }, controller.signal)
    ElMessage.success('健康档案已保存')
  }
  catch {
    // 请求拦截器显示错误，保留表单供重试。
  }
  finally {
    saving.value = false
  }
}
onMounted(load)
onUnmounted(() => controller.abort())
</script>

<template>
  <main class="mx-auto max-w-7xl px-4 py-5">
    <h1 class="m-0 font-serif">
      健康档案
    </h1>
    <p class="text-gray-500">
      记录你的身体指标，获取个性化饮食建议
    </p>
    <div v-if="failed" role="alert">
      健康档案加载失败 <ElButton @click="load">
        重试
      </ElButton>
    </div>
    <div v-else v-loading="loading" class="grid mt-8 gap-6 lg:grid-cols-[1fr_2fr]">
      <aside class="grid gap-4">
        <section class="panel">
          <div class="flex items-center justify-between">
            BMI 指数 <ElTag v-if="bmi !== null" :type="category === '正常' ? 'success' : 'warning'">
              {{ category }}
            </ElTag>
          </div>
          <strong class="my-4 block text-3xl font-serif">{{ bmi?.toFixed(2) ?? '—' }}</strong>
          <div class="relative h-1.5 rounded from-blue-500 via-yellow-400 to-red-600 bg-gradient-to-r">
            <span v-if="bmi !== null" class="absolute top-1/2 h-3 w-3 border-2 border-green-800 rounded-full border-solid bg-white -translate-x-1/2 -translate-y-1/2" :style="{ left: `${Math.max(0, Math.min(100, (bmi - 14) * 5))}%` }" />
          </div>
          <div class="mt-2 flex justify-between text-xs text-gray-500">
            <span v-for="label in ['偏瘦', '正常', '偏胖', '肥胖']" :key="label">{{ label }}</span>
          </div>
        </section>
        <section class="panel">
          <div class="flex items-center justify-between">
            每日推荐热量 <ElIcon class="text-amber-500">
              <Sunny />
            </ElIcon>
          </div><p><strong class="text-3xl font-serif">{{ calories ?? '—' }}</strong> kcal</p><small>基于 Mifflin-St Jeor 公式计算</small>
        </section>
        <section class="panel">
          <p class="mt-0">
            基础指标
          </p><div class="grid grid-cols-2 gap-5">
            <div v-for="[icon, label, value] in metrics" :key="label" class="flex items-center gap-3">
              <ElIcon class="text-green-700">
                <component :is="icon" />
              </ElIcon><div><strong>{{ value ?? '—' }}</strong><small class="block text-gray-500">{{ label }}</small></div>
            </div>
          </div>
        </section>
      </aside>
      <section class="panel min-w-0 flex flex-col">
        <ElSteps :active="step" simple>
          <ElStep v-for="title in steps" :key="title" :title="title" />
        </ElSteps>
        <h2 class="mb-1 mt-8 font-serif">
          {{ steps[step] }}
        </h2>
        <p class="mb-6 text-sm text-gray-500">
          {{ ['填写您的基本身体参数', '记录日常活动量与疾病史', '填写饮食习惯和需要避开的食物'][step] }}
        </p>
        <ElForm label-position="top" :disabled="loading || saving" class="flex flex-1 flex-col" @submit.prevent="advance">
          <div v-if="step === 0" class="grid gap-x-5 sm:grid-cols-2">
            <template v-for="field in numbers" :key="field.key">
              <ElFormItem :label="field.label" required>
                <ElInputNumber v-model="form[field.key]" :min="field.precision ? 0.1 : 1" :precision="field.precision" controls-position="right" class="w-full!" />
              </ElFormItem>
              <ElFormItem v-if="field.key === 'age'" label="性别" required>
                <ElRadioGroup v-model="form.gender">
                  <ElRadioButton :value="1">
                    男
                  </ElRadioButton><ElRadioButton :value="2">
                    女
                  </ElRadioButton>
                </ElRadioGroup>
              </ElFormItem>
            </template>
          </div>
          <template v-else-if="step === 1">
            <ElFormItem label="活动量" required>
              <ElSelect v-model="form.activityLevel" placeholder="请选择活动量">
                <ElOption v-for="([label], value) in activities" :key="value" :value="value" :label="label" />
              </ElSelect>
            </ElFormItem>
            <ElFormItem label="疾病史">
              <ElInput v-model="form.diseaseHistory" type="textarea" :rows="3" />
            </ElFormItem>
          </template>
          <template v-else>
            <ElFormItem label="每日目标热量（KCAL）">
              <ElInputNumber v-model="form.targetCalories" :min="0.01" :precision="2" placeholder="留空使用每日推荐热量" controls-position="right" class="w-full!" />
            </ElFormItem>
            <ElFormItem label="饮食偏好">
              <ElInput v-model="form.dietPreference" type="textarea" :rows="3" />
            </ElFormItem>
            <ElFormItem label="过敏原">
              <ElInput v-model="form.allergens" type="textarea" :rows="2" />
            </ElFormItem>
          </template>
          <div class="mt-auto flex justify-end pt-6">
            <ElButton v-if="step" @click="step--">
              上一步
            </ElButton><ElButton native-type="submit" color="#386b39" :loading="saving">
              {{ step === 2 ? '保存档案' : '下一步' }}
            </ElButton>
          </div>
        </ElForm>
      </section>
    </div>
  </main>
</template>

<style scoped>
.panel {
  background: var(--ep-bg-color);
  border: 1px solid var(--ep-border-color-lighter);
  border-radius: 16px;
  padding: clamp(16px, 2vw, 32px);
}
</style>
