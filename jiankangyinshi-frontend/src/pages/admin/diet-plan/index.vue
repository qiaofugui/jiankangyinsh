<script setup>
import { RefreshRight, Search, Tickets } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, shallowRef, watch } from 'vue'
import { deleteDietPlanApi, getDietPlanListApi } from '~/apis/diet-plan'
import { useAuthStore } from '~/stores/auth'
import DietPlanDetail from './DietPlanDetail.vue'

const date = shallowRef('')
const keyword = shallowRef('')
const query = shallowRef({ pageNum: 1, pageSize: 10, plan_date: date.value })
const result = shallowRef(null)
const auth = useAuthStore()
const tableRef = shallowRef(null)
const deleting = shallowRef(null)
const sourceLabels = { manual: '手动创建', recommend: '推荐生成' }
const loading = shallowRef(true)
const failed = shallowRef(false)
const rows = computed(() => result.value?.records ?? [])
const total = computed(() => result.value?.total ?? 0)

async function removePlan(id) {
  if (deleting.value != null)
    return
  deleting.value = id
  try {
    await deleteDietPlanApi(id)
    ElMessage.success('删除成功')
    refresh()
  }
  catch {
    // 请求错误由拦截器提示。
  }
  finally {
    deleting.value = null
  }
}

watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())

  loading.value = true
  failed.value = false

  try {
    const page = await getDietPlanListApi(params, signal)
    if (signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new TypeError('饮食清单列表响应格式异常')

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
    plan_date: date.value || '',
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
        饮食清单
      </h1>
    </div>

    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="饮食清单查询结果">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElDatePicker v-model="date" type="date" value-format="YYYY-MM-DD" placeholder="全部日期" aria-label="计划日期" class="[--ep-component-size:36px] max-w-full" />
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

      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载饮食清单">
        <ElTable ref="tableRef" :data="rows" row-key="id" row-class-name="cursor-pointer" stripe aria-label="饮食清单列表" @row-click="row => tableRef.toggleRowExpansion(row)">
          <ElTableColumn type="expand">
            <template #default="{ row }">
              <DietPlanDetail :key="row.id" :row="row" />
            </template>
          </ElTableColumn>
          <ElTableColumn prop="id" label="ID" min-width="70" />
          <ElTableColumn prop="planDate" label="计划日期" width="124" />
          <ElTableColumn prop="username" label="用户名" min-width="110" show-overflow-tooltip />
          <ElTableColumn prop="nickname" label="昵称" min-width="120" show-overflow-tooltip />
          <ElTableColumn prop="source" label="来源" min-width="110">
            <template #default="{ row }">
              {{ sourceLabels[row.source] ?? row.source ?? '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn prop="matchScore" label="匹配度" min-width="90">
            <template #default="{ row }">
              {{ row.matchScore ?? '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn prop="totalCalories" label="总热量（kcal）" min-width="136" />
          <ElTableColumn label="状态" width="88">
            <template #default="{ row }">
              {{ ['进行中', '已完成'][row.status] ?? '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn label="操作" fixed="right" width="120">
            <template #default="{ row }">
              <ElPopconfirm v-if="row.userId != null && String(row.userId) === String(auth.currentUser?.userInfo?.id)" title="确定删除这份饮食清单？" @confirm="removePlan(row.id)">
                <template #reference>
                  <ElButton link type="danger" :disabled="deleting != null" @click.stop>
                    删除
                  </ElButton>
                </template>
              </ElPopconfirm>
            </template>
          </ElTableColumn>
          <template #empty>
            <div class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
              <template v-if="failed">
                <span role="alert">饮食清单加载失败</span>
                <ElButton :icon="RefreshRight" @click="refresh">
                  重试
                </ElButton>
              </template>
              <span v-else-if="!loading" role="status">暂无符合条件的饮食清单</span>
            </div>
          </template>
        </ElTable>
      </div>
      <div v-if="total" class="flex flex-wrap items-center justify-between gap-3 p-4 text-sm text-[var(--ep-text-color-regular)]">
        <span role="status">共 {{ total }} 条饮食清单</span>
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
