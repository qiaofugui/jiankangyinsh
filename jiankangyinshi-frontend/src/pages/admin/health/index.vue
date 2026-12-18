<script setup>
import { FirstAidKit, RefreshRight } from '@element-plus/icons-vue'
import { computed, shallowRef, watch } from 'vue'
import { getHealthProfileListApi } from '~/apis/health-profile'

const query = shallowRef({ pageNum: 1, pageSize: 10 })
const result = shallowRef(null)
const tableRef = shallowRef(null)
const loading = shallowRef(true)
const failed = shallowRef(false)
const total = computed(() => result.value?.total ?? 0)
const genders = ['未知', '男', '女']
const activityLabels = { sedentary: '久坐', light: '轻度活动', moderate: '中度活动', active: '高度活动', very_active: '极高活动量' }

watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())
  failed.value = false
  loading.value = true
  try {
    const page = await getHealthProfileListApi(params, signal)
    if (signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new TypeError('健康档案列表响应格式异常')
    const lastPage = Math.max(1, Math.ceil(page.total / params.pageSize))
    if (params.pageNum > lastPage) {
      changePage(lastPage)
      return
    }
    result.value = page
  }
  catch {
    if (!signal.aborted) {
      result.value = null
      failed.value = true
    }
  }
  finally {
    if (!signal.aborted)
      loading.value = false
  }
}, { immediate: true })

function changePage(pageNum) {
  query.value = { ...query.value, pageNum }
}

function changePageSize(pageSize) {
  query.value = { pageNum: 1, pageSize }
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><FirstAidKit /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        健康档案
      </h1>
    </div>
    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="健康档案列表">
      <ElTable ref="tableRef" v-loading="loading" :data="result?.records ?? []" row-key="id" stripe row-class-name="cursor-pointer" element-loading-text="正在加载健康档案" @row-click="row => tableRef.toggleRowExpansion(row)">
        <ElTableColumn type="expand">
          <template #default="{ row }">
            <dl class="grid m-0 gap-4 border-t border-[var(--ep-border-color-lighter)] border-t-solid px-5 py-4 text-sm leading-6 sm:grid-cols-3">
              <div v-for="(label, field) in { dietPreference: '饮食偏好', allergens: '过敏原', diseaseHistory: '疾病史' }" :key="field" class="min-w-0">
                <dt class="font-bold">
                  {{ label }}
                </dt>
                <dd class="m-0 whitespace-pre-wrap break-words">
                  {{ row[field] || '未填写' }}
                </dd>
              </div>
            </dl>
            <div class="px-5 pb-4 text-xs text-[var(--ep-text-color-secondary)]">
              创建时间：{{ row.createTime || '—' }}
            </div>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="username" label="用户名" min-width="120" show-overflow-tooltip />
        <ElTableColumn prop="nickname" label="昵称" min-width="110" show-overflow-tooltip />
        <ElTableColumn label="性别" width="72">
          <template #default="{ row }">
            {{ genders[row.gender] ?? '—' }}
          </template>
        </ElTableColumn>
        <ElTableColumn prop="age" label="年龄" width="70" />
        <ElTableColumn prop="height" label="身高（cm）" min-width="110" />
        <ElTableColumn prop="weight" label="体重（kg）" min-width="110" />
        <ElTableColumn prop="bmi" label="BMI" width="80" />
        <ElTableColumn label="活动量" min-width="110">
          <template #default="{ row }">
            {{ activityLabels[row.activityLevel] ?? row.activityLevel ?? '—' }}
          </template>
        </ElTableColumn>
        <ElTableColumn prop="targetCalories" label="每日目标热量（kcal）" min-width="172" />
        <ElTableColumn prop="updateTime" label="更新时间" width="176" />
        <template #empty>
          <div class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
            <template v-if="failed">
              <span role="alert">健康档案加载失败</span>
              <ElButton :icon="RefreshRight" @click="changePage(query.pageNum)">
                重试
              </ElButton>
            </template>
            <span v-else-if="!loading" role="status">暂无健康档案</span>
          </div>
        </template>
      </ElTable>
      <div v-if="total" class="flex flex-wrap items-center justify-between gap-3 p-4 text-sm text-[var(--ep-text-color-regular)]">
        <span role="status">共 {{ total }} 条健康档案</span>
        <AppPagination :current-page="query.pageNum" :page-size="query.pageSize" :total="total" :disabled="loading" @update:current-page="changePage" @update:page-size="changePageSize" />
      </div>
    </section>
  </main>
</template>
