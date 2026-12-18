<script setup>
import { Food, Plus, RefreshRight, Search } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, shallowRef, watch } from 'vue'
import { deleteFoodInfoApi, getFoodInfoListApi } from '~/apis/food-info'
import { formatNutrient, nutrientFields } from './food-fields'
import FoodDetailDialog from './FoodDetailDialog.vue'
import FoodFormDialog from './FoodFormDialog.vue'

defineProps({ browseOnly: Boolean })

const keyword = shallowRef('')
const query = shallowRef({ pageNum: 1, pageSize: 10 })
const result = shallowRef(null)
const loading = shallowRef(true)
const failed = shallowRef(false)
const showFoodDialog = shallowRef(false)
const editingFood = shallowRef(null)
const showDetailDialog = shallowRef(false)
const detailFood = shallowRef(null)
const deletingFoodId = shallowRef(null)

const statuses = new Map([
  [0, { label: '正常', type: 'success' }],
  [1, { label: '禁用', type: 'danger' }],
])

const rows = computed(() => (result.value?.records ?? []).map(food => ({
  ...food,
  createdAt: food.createTime?.replace('T', ' ').slice(0, 19) || '—',
})))
const total = computed(() => result.value?.total ?? 0)
const hasFilters = computed(() => Boolean(query.value.keyword))

watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())

  loading.value = true
  failed.value = false

  try {
    const page = await getFoodInfoListApi(params, signal)
    if (signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new Error('食材信息响应格式异常')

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
  }
}

function reset() {
  keyword.value = ''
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

function openFoodDialog(food = null) {
  editingFood.value = food
  showFoodDialog.value = true
}

function openFoodDetail(food) {
  detailFood.value = food
  showDetailDialog.value = true
}

function editFromDetail(food) {
  showDetailDialog.value = false
  openFoodDialog(food)
}

function handleFoodSaved() {
  if (editingFood.value)
    refresh()
  else
    changePage(1)
}

async function handleFoodDelete(id) {
  if (loading.value || deletingFoodId.value !== null)
    return

  deletingFoodId.value = id

  try {
    await deleteFoodInfoApi(id)
    ElMessage.success('食材删除成功')
    refresh()
  }
  catch {
    // The request interceptor displays the error.
  }
  finally {
    deletingFoodId.value = null
  }
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><Food /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        食材信息
      </h1>
    </div>

    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="食材查询结果">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElInput
          v-model="keyword"
          :prefix-icon="Search"
          placeholder="食材名称或分类"
          aria-label="食材名称或分类"
          class="[--ep-component-size:36px] min-w-0 flex-[0_1_280px]"
          clearable
        />
        <div class="flex flex-wrap gap-2">
          <ElButton type="primary" native-type="submit" :icon="Search" class="h-9! px-3.5!">
            查询
          </ElButton>
          <ElButton :icon="RefreshRight" class="m-0! h-9! px-3.5!" @click="reset">
            重置
          </ElButton>
          <ElButton v-if="!browseOnly" type="primary" :icon="Plus" class="m-0! h-9! px-3.5!" :disabled="deletingFoodId !== null" @click="openFoodDialog()">
            新增食材
          </ElButton>
        </div>
        <p class="m-0 text-xs text-[var(--ep-text-color-regular)] sm:ml-auto">
          营养成分以每 100 克计
        </p>
      </form>

      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载食材信息">
        <ElTable
          :data="rows"
          row-key="id"
          class="w-full"
          aria-label="食材信息列表"
          stripe
        >
          <ElTableColumn v-if="!browseOnly" prop="id" label="ID" width="64" />
          <ElTableColumn label="食材" min-width="196">
            <template #default="{ row, $index }">
              <div class="flex items-center gap-3 py-1">
                <ElAvatar
                  :src="row.image || undefined"
                  :size="44"
                  shape="square"
                  class="flex-none rounded-lg! bg-[var(--ep-color-primary-light-9)]! text-[var(--ep-color-primary)]!"
                  alt=""
                  aria-hidden="true"
                >
                  <ElIcon :size="22">
                    <Food />
                  </ElIcon>
                </ElAvatar>
                <div class="min-w-0 flex flex-col gap-1 leading-5">
                  <div class="min-w-0 flex items-baseline gap-1 text-xs">
                    <span v-if="$index === 0" class="flex-none">名称：</span>
                    <span class="min-w-0 flex-1 truncate text-[var(--ep-text-color-primary)] font-semibold" :title="row.foodName">{{ row.foodName || '--' }}</span>
                  </div>
                  <div class="min-w-0 flex items-baseline gap-1 text-xs">
                    <span v-if="$index === 0" class="flex-none">描述：</span>
                    <span class="min-w-0 flex-1 truncate text-[13px] text-[var(--ep-text-color-regular)]" :title="row.description">{{ row.description || '--' }}</span>
                  </div>
                </div>
              </div>
            </template>
          </ElTableColumn>
          <ElTableColumn label="分类" min-width="112" show-overflow-tooltip>
            <template #default="{ row }">
              {{ row.categoryName || '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn
            v-for="field in nutrientFields"
            :key="field.key"
            :label="`${field.label}（${field.unit}）`"
            :min-width="field.minWidth"
            align="right"
          >
            <template #default="{ row }">
              <span class="tabular-nums">{{ formatNutrient(row[field.key]) }}</span>
            </template>
          </ElTableColumn>
          <ElTableColumn label="状态" width="88" align="center">
            <template #default="{ row }">
              <ElTag v-if="statuses.has(row.status)" :type="statuses.get(row.status)?.type" effect="light" round>
                {{ statuses.get(row.status)?.label }}
              </ElTag>
              <span v-else>—</span>
            </template>
          </ElTableColumn>
          <ElTableColumn v-if="!browseOnly" prop="createdAt" label="创建时间" width="176" />
          <ElTableColumn label="操作" :width="browseOnly ? 80 : 188" fixed="right" align="center">
            <template #default="{ row }">
              <div class="flex items-center justify-center gap-3">
                <ElButton type="primary" link :aria-label="`查看食材 ${row.foodName} 的详情`" :disabled="loading || deletingFoodId !== null" @click="openFoodDetail(row)">
                  详情
                </ElButton>
                <ElButton v-if="!browseOnly" type="primary" link class="m-0!" :aria-label="`编辑食材 ${row.foodName}`" :disabled="loading || deletingFoodId !== null" @click="openFoodDialog(row)">
                  编辑
                </ElButton>
                <ElPopconfirm
                  v-if="!browseOnly"
                  :title="`确定删除食材「${row.foodName}」吗？`"
                  :width="280"
                  confirm-button-text="删除"
                  confirm-button-type="danger"
                  cancel-button-text="取消"
                  @confirm="handleFoodDelete(row.id)"
                >
                  <template #reference>
                    <ElButton
                      type="danger"
                      link
                      class="m-0!"
                      :aria-label="`删除食材 ${row.foodName}`"
                      :disabled="loading || deletingFoodId !== null"
                      :loading="deletingFoodId === row.id"
                    >
                      删除
                    </ElButton>
                  </template>
                </ElPopconfirm>
              </div>
            </template>
          </ElTableColumn>
          <template #empty>
            <div v-if="failed" class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
              <span role="alert">食材信息加载失败</span>
              <ElButton :icon="RefreshRight" class="h-9! px-3.5!" @click="refresh">
                重试
              </ElButton>
            </div>
            <div v-else-if="!loading" class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
              <span role="status">{{ hasFilters ? '没有符合条件的食材' : '暂无食材信息' }}</span>
              <ElButton v-if="hasFilters" class="h-9! px-3.5!" @click="reset">
                清除筛选
              </ElButton>
            </div>
          </template>
        </ElTable>
      </div>

      <div v-if="total" class="flex flex-wrap items-center justify-between gap-3 p-4 text-sm text-[var(--ep-text-color-regular)]">
        <span role="status">共 {{ total }} 条食材</span>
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

    <FoodFormDialog v-if="!browseOnly" v-model="showFoodDialog" :food="editingFood" @saved="handleFoodSaved" />
    <FoodDetailDialog v-model="showDetailDialog" :food="detailFood" :browse-only="browseOnly" @edit="editFromDetail" />
  </main>
</template>
