<script setup>
import { ArrowDown, Calendar, Moon, RefreshRight, Search, Sunny, Sunrise } from '@element-plus/icons-vue'
import dayjs from 'dayjs'
import { ElMessage } from 'element-plus'
import { computed, shallowRef, watch } from 'vue'
import { getRecommendRecordListApi } from '~/apis/recommend-record'
import { meals } from '../recommend-options'
import RecommendationDetail from '../RecommendationDetail.vue'

const date = shallowRef(dayjs().format('YYYY-MM-DD'))
const keyword = shallowRef('')
const query = shallowRef({ pageNum: 1, pageSize: 10, recommend_date: date.value })
const result = shallowRef(null)
const loading = shallowRef(true)
const failed = shallowRef(false)
const mealIcons = { breakfast: Sunrise, lunch: Sunny, dinner: Moon }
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
      throw new TypeError('每日推荐列表响应格式异常')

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
  if (!date.value) {
    ElMessage.warning('请选择推荐日期')
    return
  }
  query.value = {
    pageNum: 1,
    pageSize: query.value.pageSize,
    keyword: keyword.value.trim() || undefined,
    recommend_date: date.value,
  }
}

function reset() {
  keyword.value = ''
  date.value = dayjs().format('YYYY-MM-DD')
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
        <ElIcon :size="24"><Calendar /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        每日推荐
      </h1>
    </div>

    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="每日推荐查询结果">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElDatePicker v-model="date" type="date" value-format="YYYY-MM-DD" placeholder="请选择推荐日期" aria-label="推荐日期（必填）" class="[--ep-component-size:36px] max-w-full" />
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

      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载每日推荐列表">
        <div class="grid min-h-24 gap-3 px-4 pb-4">
          <details v-for="row in rows" :key="row.id" class="border border-[var(--ep-border-color-light)] rounded-xl border-solid [&[open]>summary>span:last-child>i]:rotate-180 hover:border-[var(--ep-border-color)]">
            <summary class="grid grid-cols-[minmax(0,1fr)_auto] cursor-pointer list-none items-center gap-4 rounded-[inherit] px-5 py-4 lg:grid-cols-[minmax(140px,190px)_minmax(0,1fr)_auto] [&::-webkit-details-marker]:hidden focus-visible:outline-2 focus-visible:outline-[var(--ep-color-primary)] focus-visible:outline-solid" title="展开或收起推荐详情">
              <span class="min-w-0 flex items-center gap-3">
                <ElAvatar :size="40" :src="row.avatar || undefined" class="flex-none">{{ (row.nickname || row.username || '用').slice(0, 1) }}</ElAvatar>
                <span class="grid min-w-0 gap-1">
                  <strong class="truncate" :title="row.nickname || row.username">{{ row.nickname || row.username || '—' }}</strong>
                  <span class="flex items-center gap-2 text-xs text-[var(--ep-text-color-secondary)]">
                    <ElTag v-if="row.source" size="small" type="success" effect="plain">{{ row.source }}</ElTag>{{ row.recommendDate }}
                  </span>
                </span>
              </span>
              <span class="grid col-span-full row-start-2 gap-2.5 lg:col-span-1 lg:row-start-auto sm:grid-cols-3">
                <span v-for="(label, key) in meals" :key="key" class="flex items-center gap-2.5 rounded-[9px] bg-[var(--ep-fill-color-light)] px-3 py-2.5" :title="`${label} · ${row.plan?.[key]?.name || '—'}`">
                  <ElIcon :size="18" class="flex-none text-[var(--ep-color-primary)]" aria-hidden="true">
                    <component :is="mealIcons[key]" />
                  </ElIcon>
                  <span class="grid min-w-0 gap-1">
                    <span class="text-xs text-[var(--ep-text-color-regular)]">{{ label }}</span><span class="truncate text-sm font-semibold">{{ row.plan?.[key]?.name || '—' }}</span>
                    <small class="text-[var(--ep-text-color-regular)]">{{ row.plan?.[key]?.calories ?? '—' }} kcal</small>
                  </span>
                </span>
              </span>
              <span class="flex items-center gap-3 whitespace-nowrap"><span class="grid justify-items-end"><span class="text-xs text-[var(--ep-text-color-regular)]">全天热量</span><span class="tabular-nums"><strong class="text-[21px]">{{ row.plan?.totalCalories ?? '—' }}</strong> <small class="text-[var(--ep-text-color-secondary)]">kcal</small></span></span><ElIcon aria-hidden="true" class="text-[var(--ep-text-color-secondary)]"><ArrowDown /></ElIcon></span>
            </summary>
            <RecommendationDetail :row="row" />
          </details>
          <div v-if="failed" class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
            <span role="alert">每日推荐列表加载失败</span>
            <ElButton :icon="RefreshRight" class="h-9! px-3.5!" @click="refresh">
              重试
            </ElButton>
          </div>
          <div v-else-if="!loading && !rows.length" class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
            <span role="status">没有符合条件的推荐记录</span>
          </div>
        </div>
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
