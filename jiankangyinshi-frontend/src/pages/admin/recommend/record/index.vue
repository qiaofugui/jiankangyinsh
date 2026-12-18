<script setup>
import { RefreshRight, Search, Tickets } from '@element-plus/icons-vue'
import { computed, shallowRef, watch } from 'vue'
import { getRecommendRecordListApi } from '~/apis/recommend-record'
import { feedbackLabels } from '../recommend-options'
import RecommendationDetail from '../RecommendationDetail.vue'

const date = shallowRef('')
const keyword = shallowRef('')
const query = shallowRef({ pageNum: 1, pageSize: 10, recommend_date: date.value })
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
  const { signal } = controller
  onCleanup(() => controller.abort())

  loading.value = true
  failed.value = false

  try {
    const page = await getRecommendRecordListApi(params, signal)
    if (signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new TypeError('推荐记录列表响应格式异常')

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

function search() {
  query.value = {
    pageNum: 1,
    pageSize: query.value.pageSize,
    keyword: keyword.value.trim() || undefined,
    recommend_date: date.value || '',
  }
}

function reset() {
  keyword.value = ''
  date.value = ''
  search()
}

function refresh() {
  query.value = { ...query.value }
}

function changePage(pageNum) {
  query.value = { ...query.value, pageNum }
}

function changePageSize(pageSize) {
  query.value = { ...query.value, pageNum: 1, pageSize }
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><Tickets /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        推荐记录
      </h1>
    </div>

    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="推荐记录查询结果">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElDatePicker v-model="date" type="date" value-format="YYYY-MM-DD" placeholder="全部日期" aria-label="推荐日期" class="[--ep-component-size:36px] max-w-full" />
        <ElInput
          v-model="keyword"
          :prefix-icon="Search"
          placeholder="用户名或昵称"
          aria-label="用户名或昵称"
          class="[--ep-component-size:36px] min-w-0 flex-[0_1_260px]"
          clearable
        />
        <div class="flex flex-wrap gap-2">
          <ElButton type="primary" native-type="submit" :icon="Search" class="h-9! px-3.5!">
            查询
          </ElButton>
          <ElButton :icon="RefreshRight" class="m-0! h-9! px-3.5!" @click="reset">
            重置
          </ElButton>
        </div>
      </form>

      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载推荐记录">
        <ElTable ref="tableRef" :data="rows" row-key="id" row-class-name="cursor-pointer" stripe aria-label="推荐记录列表" @row-click="row => tableRef.toggleRowExpansion(row)">
          <ElTableColumn type="expand">
            <template #default="{ row }">
              <RecommendationDetail :row="row" />
            </template>
          </ElTableColumn>
          <ElTableColumn prop="id" label="ID" min-width="70" />
          <ElTableColumn prop="recommendDate" label="推荐日期" width="124" />
          <ElTableColumn prop="username" label="用户名" min-width="110" show-overflow-tooltip />
          <ElTableColumn prop="nickname" label="昵称" min-width="120" show-overflow-tooltip />
          <ElTableColumn prop="source" label="来源" width="78" />
          <ElTableColumn label="全天热量（kcal）" min-width="135" align="right">
            <template #default="{ row }">
              {{ row.plan?.totalCalories ?? '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn label="用户反馈" width="100" align="center">
            <template #default="{ row }">
              {{ feedbackLabels.get(row.feedback) || row.feedback || '暂无反馈' }}
            </template>
          </ElTableColumn>
          <ElTableColumn prop="createTime" label="创建时间" width="176" />
          <template #empty>
            <div class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
              <template v-if="failed">
                <span role="alert">推荐记录加载失败</span>
                <ElButton :icon="RefreshRight" @click="refresh">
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
        <AppPagination
          :current-page="query.pageNum"
          :page-size="query.pageSize"
          :total="total"
          :disabled="loading"
          @update:current-page="changePage"
          @update:page-size="changePageSize"
        />
      </div>
    </section>
  </main>
</template>
