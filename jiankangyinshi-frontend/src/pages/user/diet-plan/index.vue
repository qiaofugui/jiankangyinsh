<script setup>
import { Calendar, Check, Delete, MagicStick, Plus } from '@element-plus/icons-vue'
import dayjs from 'dayjs'
import { ElMessage } from 'element-plus'
import { onUnmounted, ref, shallowRef, watch } from 'vue'
import { addDietPlanApi, completeDietPlanApi, deleteDietPlanApi, generateMyDietPlanApi, getMyDietPlansApi } from '~/apis/diet-plan'
import { meals } from '~/pages/admin/recommend/recommend-options'

const mealLabels = { ...meals, snack: '加餐' }
const query = shallowRef({ pageNum: 1, pageSize: 10, plan_date: undefined })
const result = shallowRef(null)
const loading = ref(true)
const failed = ref(false)
const dialog = ref(false)
const description = ref('')
const planDate = ref('')
const items = ref([])
const generating = ref(false)
const source = ref('manual')
const busy = ref(false)
const deletingId = ref(null)
const lifetime = new AbortController()
onUnmounted(() => lifetime.abort())

function updateQuery(changes) {
  query.value = { ...query.value, ...changes }
}
watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  loading.value = true
  failed.value = false
  try {
    const page = await getMyDietPlansApi(params, controller.signal)
    if (!controller.signal.aborted)
      result.value = page
  }
  catch {
    if (!controller.signal.aborted) {
      failed.value = true
      result.value = null
    }
  }
  finally {
    if (!controller.signal.aborted)
      loading.value = false
  }
}, { immediate: true })
function addItem(mealType) {
  items.value.push({ mealType, foodName: '', amount: 1, unit: '份', calories: null })
}
function openDialog() {
  dialog.value = true
  source.value = 'manual'
  description.value = ''
  planDate.value = query.value.plan_date || dayjs().format('YYYY-MM-DD')
  items.value = Object.keys(mealLabels).map(mealType => ({ mealType, foodName: '', amount: 1, unit: '份', calories: null }))
}
async function generateItems() {
  if (busy.value)
    return
  if (!description.value.trim())
    return ElMessage.warning('请输入食材或饮食需求')
  busy.value = true
  generating.value = true
  try {
    const plan = await generateMyDietPlanApi(description.value.trim(), lifetime.signal)
    if (!plan?.items?.length)
      return ElMessage.warning('未生成食物明细，请调整需求后重试')
    if (plan.items.some(item => !Object.hasOwn(mealLabels, item?.mealType)))
      return ElMessage.warning('生成的食物餐次无效，请重新生成')
    items.value = plan.items
    source.value = 'recommend'
    ElMessage.success('已填入食物明细')
  }
  catch {
    // 请求失败时保留原有明细。
  }
  finally {
    generating.value = false
    busy.value = false
  }
}
async function save() {
  if (busy.value)
    return
  if (!planDate.value || !items.value.length || items.value.some(item => !item.foodName.trim() || !item.unit.trim() || !(item.amount > 0) || !Number.isFinite(item.calories)))
    return ElMessage.warning('请填写日期和每项食物的名称、用量、单位及热量')
  busy.value = true
  try {
    await addDietPlanApi({ planDate: planDate.value, source: source.value, items: items.value }, lifetime.signal)
    dialog.value = false
    updateQuery({ pageNum: 1, plan_date: planDate.value })
    ElMessage.success('清单已创建')
  }
  catch {
    // 请求失败时保留已输入的内容。
  }
  finally {
    busy.value = false
  }
}
async function complete(row) {
  if (busy.value || row.status !== 0)
    return
  busy.value = true
  try {
    await completeDietPlanApi(row.id, lifetime.signal)
    ElMessage.success('已标记完成')
    updateQuery({})
  }
  catch {
    // 请求错误由拦截器提示。
  }
  finally {
    busy.value = false
  }
}
async function remove(row) {
  if (busy.value || deletingId.value !== null)
    return
  deletingId.value = row.id
  try {
    await deleteDietPlanApi(row.id)
    ElMessage.success('饮食清单已删除')
    const total = result.value?.total ?? 0
    const lastPage = Math.max(1, Math.ceil((total - 1) / query.value.pageSize))
    updateQuery({ pageNum: Math.min(query.value.pageNum, lastPage) })
  }
  catch {
    // 请求错误由拦截器提示。
  }
  finally {
    deletingId.value = null
  }
}
</script>

<template>
  <main class="mx-auto max-w-6xl px-4 py-5">
    <header class="mb-5 flex flex-wrap items-center justify-between gap-3">
      <h1 class="m-0 flex items-center gap-2 text-2xl">
        <ElIcon><Calendar /></ElIcon>饮食清单
      </h1>
    </header>
    <section class="rounded-xl bg-[var(--ep-bg-color)] p-4">
      <div class="flex flex-wrap items-center gap-3">
        <ElDatePicker :model-value="query.plan_date" value-format="YYYY-MM-DD" placeholder="按计划日期筛选" aria-label="计划日期筛选" clearable @update:model-value="date => updateQuery({ plan_date: date || undefined, pageNum: 1 })" />
        <ElButton class="flex-none w-fit! px-3!" type="primary" :icon="Plus" :disabled="busy" @click="openDialog">
          创建清单
        </ElButton>
      </div>
      <ElTable v-loading="loading" :data="result?.records ?? []" row-key="id" class="mt-4" empty-text="暂无饮食清单">
        <ElTableColumn type="expand">
          <template #default="{ row }">
            <ul v-if="row.items?.length" class="space-y-2">
              <li v-for="item in row.items" :key="item.id">
                {{ mealLabels[item.mealType] || item.mealType }} · {{ item.foodName }} · {{ item.amount }} {{ item.unit }} · {{ item.calories ?? '—' }} kcal
              </li>
            </ul><p v-else>
              暂无食物明细
            </p>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="planDate" label="计划日期" min-width="135" />
        <ElTableColumn label="来源">
          <template #default="{ row }">
            {{ { manual: '手动创建', recommend: '推荐生成' }[row.source] ?? '—' }}
          </template>
        </ElTableColumn>
        <ElTableColumn prop="totalCalories" label="总热量（kcal）" min-width="130" />
        <ElTableColumn label="状态">
          <template #default="{ row }">
            {{ ['进行中', '已完成'][row.status] ?? '—' }}
          </template>
        </ElTableColumn>
        <ElTableColumn label="操作" width="180">
          <template #default="{ row }">
            <div class="flex items-center gap-2">
              <ElButton v-if="row.status === 0" link type="primary" :icon="Check" :disabled="busy || loading || deletingId !== null" @click="complete(row)">
                标记完成
              </ElButton>
              <ElPopconfirm title="确定删除这条饮食清单吗？" confirm-button-text="删除" confirm-button-type="danger" cancel-button-text="取消" @confirm="remove(row)">
                <template #reference>
                  <ElButton link type="danger" :icon="Delete" :disabled="busy || loading || deletingId !== null" :loading="deletingId === row.id">
                    删除
                  </ElButton>
                </template>
              </ElPopconfirm>
            </div>
          </template>
        </ElTableColumn>
        <template #empty>
          <span v-if="failed">清单加载失败 <ElButton link @click="updateQuery({})">重试</ElButton></span><span v-else-if="!loading">暂无饮食清单</span>
        </template>
      </ElTable>
      <AppPagination v-if="result?.total" class="mt-4" :total="result.total" :page-size="query.pageSize" :current-page="query.pageNum" :disabled="loading" @update:page-size="pageSize => updateQuery({ pageSize, pageNum: 1 })" @update:current-page="pageNum => updateQuery({ pageNum })" />
    </section>
    <ElDialog v-model="dialog" title="创建清单" width="min(720px, 94vw)" :show-close="!busy" :close-on-click-modal="false" :close-on-press-escape="!busy">
      <ElForm label-position="top" :disabled="busy" @submit.prevent="save">
        <ElFormItem label="食材或饮食需求">
          <ElInput v-model="description" type="textarea" :rows="4" placeholder="例如：用番茄、鸡蛋和西兰花安排今日三餐" />
        </ElFormItem>
        <ElButton class="mb-4 w-fit! px-3!" :icon="MagicStick" :loading="generating" @click="generateItems">
          AI 生成
        </ElButton>
        <ElFormItem label="计划日期" required>
          <ElDatePicker v-model="planDate" value-format="YYYY-MM-DD" />
        </ElFormItem>
        <fieldset v-for="(label, mealType) in mealLabels" :key="mealType" class="mb-3 border border-gray-200 rounded border-solid p-3">
          <legend>{{ label }}</legend>
          <div v-for="(item, index) in items.filter(entry => entry.mealType === mealType)" :key="index" class="grid items-start gap-x-3 sm:grid-cols-[minmax(180px,2fr)_minmax(100px,1fr)_minmax(90px,0.7fr)_minmax(140px,1fr)_auto]">
            <ElFormItem label="食物名称" class="min-w-0">
              <ElInput v-model.trim="item.foodName" />
            </ElFormItem>
            <ElFormItem label="用量" class="min-w-0">
              <ElInputNumber v-model="item.amount" :min="0.01" controls-position="right" class="w-full!" />
            </ElFormItem>
            <ElFormItem label="单位" class="min-w-0">
              <ElInput v-model.trim="item.unit" />
            </ElFormItem>
            <ElFormItem label="热量（kcal）" class="min-w-0">
              <ElInputNumber v-model="item.calories" :min="0" controls-position="right" class="w-full!" />
            </ElFormItem>
            <ElButton link class="mt-8! w-fit!" type="danger" @click="items.splice(items.indexOf(item), 1)">
              移除
            </ElButton>
          </div>
          <ElButton class="w-fit! px-3!" :icon="Plus" @click="addItem(mealType)">
            添加食物
          </ElButton>
        </fieldset>
      </ElForm>
      <template #footer>
        <ElButton :disabled="busy" @click="dialog = false">
          取消
        </ElButton><ElButton type="primary" :disabled="generating" :loading="busy && !generating" @click="save">
          保存清单
        </ElButton>
      </template>
    </ElDialog>
  </main>
</template>
