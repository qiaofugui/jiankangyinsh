<script setup>
import { RefreshRight, Search, Tickets } from '@element-plus/icons-vue'
import { computed, shallowRef, watch } from 'vue'
import { getMyRecommendRecordListApi } from '~/apis/recommend-record'
import { feedbackLabels } from '~/pages/admin/recommend/recommend-options'
import RecommendationDetail from '~/pages/admin/recommend/RecommendationDetail.vue'

const date = shallowRef('')
const query = shallowRef({ pageNum: 1, pageSize: 10 })
const result = shallowRef(null)
const tableRef = shallowRef(null)
const loading = shallowRef(true)
const failed = shallowRef(false)
const rows = computed(() => (result.value?.records ?? []).map(record => ({ ...record, plan: parsePlan(record.content) })))
const total = computed(() => result.value?.total ?? 0)

function parsePlan(text) {
  try {
    return JSON.parse(text)
  }
  catch {
    return null
  }
}
watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  loading.value = true
  failed.value = false
  try {
    const page = await getMyRecommendRecordListApi(params, controller.signal)
    if (controller.signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new TypeError('推荐记录响应格式异常')
    const lastPage = Math.max(1, Math.ceil(page.total / params.pageSize))
    if (params.pageNum > lastPage) {
      updateQuery({ pageNum: lastPage })
      return
    }
    result.value = page
  }
  catch {
    if (!controller.signal.aborted) {
      result.value = null
      failed.value = true
    }
  }
  finally {
    if (!controller.signal.aborted)
      loading.value = false
  }
}, { immediate: true })
function updateQuery(changes) {
  query.value = { ...query.value, ...changes }
}
function search() {
  updateQuery({ pageNum: 1, recommend_date: date.value || undefined })
}
function reset() {
  date.value = ''
  updateQuery({ pageNum: 1, recommend_date: undefined })
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true"><ElIcon :size="24"><Tickets /></ElIcon></span>
      <h1 class="m-0 text-2xl leading-snug">
        推荐记录
      </h1>
    </div>
    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="我的推荐记录">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElDatePicker v-model="date" type="date" value-format="YYYY-MM-DD" placeholder="全部日期" aria-label="推荐日期" class="[--ep-component-size:36px] max-w-full" />
        <ElButton type="primary" native-type="submit" :icon="Search" class="h-9! px-3.5!">
          查询
        </ElButton>
        <ElButton :icon="RefreshRight" class="m-0! h-9! px-3.5!" @click="reset">
          重置
        </ElButton>
      </form>
      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载推荐记录">
        <ElTable ref="tableRef" :data="rows" row-key="id" row-class-name="cursor-pointer" stripe aria-label="推荐记录列表" @row-click="row => tableRef.toggleRowExpansion(row)">
          <ElTableColumn type="expand">
            <template #default="{ row }">
              <RecommendationDetail :row="row" />
            </template>
          </ElTableColumn>
          <ElTableColumn prop="recommendDate" label="推荐日期" width="124" />
          <ElTableColumn prop="source" label="来源" width="100" />
          <ElTableColumn label="全天热量（kcal）" min-width="135" align="right">
            <template #default="{ row }">
              {{ row.plan?.totalCalories ?? '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn label="用户反馈" width="110" align="center">
            <template #default="{ row }">
              {{ feedbackLabels.get(row.feedback) || row.feedback || '暂无反馈' }}
            </template>
          </ElTableColumn>
          <ElTableColumn prop="createTime" label="创建时间" width="176" />
          <template #empty>
            <div class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
              <template v-if="failed">
                <span role="alert">推荐记录加载失败</span><ElButton :icon="RefreshRight" @click="updateQuery({})">
                  重试
                </ElButton>
              </template>
              <span v-else-if="!loading" role="status">暂无符合条件的推荐记录</span>
            </div>
          </template>
        </ElTable>
      </div>
      <div v-if="total" class="flex flex-wrap items-center justify-between gap-3 p-4 text-sm text-[var(--ep-text-color-regular)]">
        <span role="status">共 {{ total }} 条推荐记录</span>
        <AppPagination :current-page="query.pageNum" :page-size="query.pageSize" :total="total" :disabled="loading" @update:current-page="pageNum => updateQuery({ pageNum })" @update:page-size="pageSize => updateQuery({ pageNum: 1, pageSize })" />
      </div>
    </section>
  </main>
</template>
