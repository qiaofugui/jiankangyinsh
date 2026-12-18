<script setup>
import { DataBoard, RefreshRight } from '@element-plus/icons-vue'
import { computed, onMounted, onUnmounted, shallowRef } from 'vue'
import { getAdminChartsApi, getAdminStatsApi } from '~/apis/dashboard'
import { getActiveNoticesApi } from '~/apis/notice'
import DashboardChart from './DashboardChart.vue'

const metrics = [
  ['userCount', '用户总数'],
  ['foodCount', '食材总数'],
  ['recipeCount', '食谱总数'],
  ['todayRecommendCount', '今日推荐次数'],
  ['todayNewUsers', '今日新增用户'],
  ['profileCount', '健康档案完善数'],
]
const stats = shallowRef(null)
const charts = shallowRef(null)
const notices = shallowRef(null)
const loading = shallowRef(true)
const controller = new AbortController()
const trendOption = computed(() => {
  const days = charts.value.recommendTrend
  return {
    backgroundColor: 'transparent',
    tooltip: { trigger: 'axis' },
    grid: { left: 42, right: 24, top: 24, bottom: 32 },
    xAxis: { type: 'category', data: days.map(day => day.date) },
    yAxis: { type: 'value', minInterval: 1 },
    series: [{ name: '推荐次数', type: 'line', smooth: true, data: days.map(day => day.count) }],
  }
})
const categoryOption = computed(() => ({
  backgroundColor: 'transparent',
  tooltip: { trigger: 'item', formatter: '{b}：{c} 种（{d}%）' },
  legend: { type: 'scroll', bottom: 0 },
  series: [{
    name: '食材分类',
    type: 'pie',
    radius: ['40%', '67%'],
    center: ['50%', '44%'],
    label: { show: true, position: 'outside', formatter: '{b}' },
    data: charts.value.categoryDistribution,
  }],
}))

async function refresh() {
  loading.value = true
  const [statsResult, chartsResult, noticesResult] = await Promise.allSettled([
    getAdminStatsApi(controller.signal),
    getAdminChartsApi(controller.signal),
    getActiveNoticesApi(controller.signal),
  ])
  if (controller.signal.aborted)
    return

  stats.value = statsResult.status === 'fulfilled' ? statsResult.value : null
  charts.value = chartsResult.status === 'fulfilled' ? chartsResult.value : null
  notices.value = noticesResult.status === 'fulfilled' ? noticesResult.value : null
  loading.value = false
}

onMounted(refresh)
onUnmounted(() => controller.abort())
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]" :aria-busy="loading">
    <header class="flex items-center gap-3">
      <span class="grid h-11 w-11 place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]">
        <ElIcon :size="24"><DataBoard /></ElIcon>
      </span>
      <h1 class="m-0 flex-1 text-2xl">
        管理员首页
      </h1>
      <ElButton :icon="RefreshRight" :loading="loading" @click="refresh">
        刷新
      </ElButton>
    </header>

    <ElAlert v-if="!loading && !stats" title="统计数据加载失败，请点击刷新重试" type="error" :closable="false" />
    <dl v-else class="grid grid-cols-2 m-0 gap-3 md:grid-cols-3 xl:grid-cols-6">
      <div v-for="[key, label] in metrics" :key="key" class="panel">
        <dt class="text-sm text-[var(--ep-text-color-secondary)]">
          {{ label }}
        </dt>
        <dd class="m-0 mt-2 text-3xl font-semibold tabular-nums">
          {{ stats?.[key] ?? '—' }}
        </dd>
      </div>
    </dl>

    <ElAlert v-if="!loading && !charts" title="图表数据加载失败，请点击刷新重试" type="error" :closable="false" />
    <div v-else class="grid min-w-0 items-start gap-4 lg:grid-cols-2">
      <section class="panel">
        <h2 class="m-0 mb-5 text-lg">
          近 7 天推荐次数
        </h2>
        <ElSkeleton v-if="!charts" animated :rows="4" />
        <DashboardChart v-else :option="trendOption" aria-label="近 7 天推荐次数折线图" />
      </section>
      <section class="panel">
        <h2 class="m-0 mb-5 text-lg">
          食材分类分布
        </h2>
        <ElSkeleton v-if="!charts" animated :rows="4" />
        <ElEmpty v-else-if="!charts.categoryDistribution.length" description="暂无分类食材" :image-size="64" />
        <DashboardChart v-else :option="categoryOption" aria-label="食材分类分布环形图" />
      </section>
    </div>

    <section class="panel" aria-labelledby="dashboard-notices">
      <h2 id="dashboard-notices" class="m-0 mb-5 text-lg">
        系统公告
      </h2>
      <ElSkeleton v-if="loading && !notices" animated :rows="3" />
      <ElAlert v-else-if="!notices" title="系统公告加载失败，请点击刷新重试" type="error" :closable="false" />
      <ElEmpty v-else-if="!notices.length" description="暂无系统公告" :image-size="64" />
      <ul v-else class="m-0 list-none p-0">
        <li v-for="notice in notices" :key="notice.id" class="border-t border-[var(--ep-border-color-lighter)] border-t-solid py-3 first:border-t-0">
          <div class="flex flex-wrap items-baseline justify-between gap-2">
            <h3 class="m-0 break-all text-base font-semibold">
              {{ notice.title }}
            </h3>
            <time v-if="notice.createTime" :datetime="notice.createTime" class="text-xs text-[var(--ep-text-color-secondary)]">{{ notice.createTime.replace('T', ' ').slice(0, 16) }}</time>
          </div>
          <p class="mb-0 mt-2 whitespace-pre-wrap break-words text-sm leading-relaxed">
            {{ notice.content }}
          </p>
        </li>
      </ul>
    </section>
  </main>
</template>

<style scoped>
.panel {
  min-width: 0;
  padding: 1.25rem;
  border: 1px solid var(--ep-border-color-light);
  border-radius: 0.75rem;
  background: var(--ep-bg-color);
}
</style>
