<script setup>
import { Notebook, Plus, RefreshRight, Search } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, shallowRef, watch } from 'vue'
import { deleteFoodRecipeApi, getFoodRecipeListApi } from '~/apis/food-recipe'
import { formatNutrient } from '../list/food-fields'
import { mealTypes, recipeStatuses } from './recipe-options'
import RecipeDetailDialog from './RecipeDetailDialog.vue'
import RecipeFormDialog from './RecipeFormDialog.vue'

defineProps({ browseOnly: Boolean })

const keyword = shallowRef('')
const mealType = shallowRef('')
const query = shallowRef({ pageNum: 1, pageSize: 10 })
const result = shallowRef(null)
const loading = shallowRef(true)
const failed = shallowRef(false)
const showFormDialog = shallowRef(false)
const editingRecipe = shallowRef(null)
const showDetailDialog = shallowRef(false)
const detailRecipe = shallowRef(null)
const deletingRecipeId = shallowRef(null)

const mealNames = new Map(mealTypes.map(meal => [meal.value, meal.label]))
const rows = computed(() => (result.value?.records ?? []).map(recipe => ({
  ...recipe,
  mealLabel: mealNames.get(recipe.mealType) || '—',
  statusLabel: recipeStatuses.get(recipe.status)?.label,
  statusType: recipeStatuses.get(recipe.status)?.type,
  createdAt: recipe.createTime?.replace('T', ' ').slice(0, 19) || '—',
})))
const total = computed(() => result.value?.total ?? 0)
const hasFilters = computed(() => Boolean(query.value.keyword || query.value.mealType))

watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())

  loading.value = true
  failed.value = false

  try {
    const page = await getFoodRecipeListApi(params, signal)
    if (signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new TypeError('食谱列表响应格式异常')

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
    mealType: mealType.value || undefined,
  }
}

function reset() {
  keyword.value = ''
  mealType.value = ''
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

function openRecipeForm(recipe = null) {
  editingRecipe.value = recipe
  showFormDialog.value = true
}

function openRecipeDetail(recipe) {
  detailRecipe.value = recipe
  showDetailDialog.value = true
}

function editFromDetail(recipe) {
  showDetailDialog.value = false
  openRecipeForm(recipe)
}

function handleRecipeSaved() {
  if (editingRecipe.value)
    refresh()
  else
    reset()
}

async function handleRecipeDelete(id) {
  if (loading.value || deletingRecipeId.value !== null)
    return

  deletingRecipeId.value = id

  try {
    await deleteFoodRecipeApi(id)
    ElMessage.success('食谱删除成功')
    refresh()
  }
  catch {
    // The request interceptor displays the error.
  }
  finally {
    deletingRecipeId.value = null
  }
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><Notebook /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        食谱管理
      </h1>
    </div>

    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="食谱查询结果">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElInput
          v-model="keyword"
          :prefix-icon="Search"
          placeholder="食谱名称"
          aria-label="食谱名称"
          class="[--ep-component-size:36px] min-w-0 flex-[0_1_260px]"
          clearable
        />
        <ElSelect
          v-model="mealType"
          placeholder="全部餐次"
          aria-label="餐次筛选"
          class="[--ep-component-size:36px] min-w-0 flex-[0_1_160px]"
          clearable
        >
          <ElOption v-for="meal in mealTypes" :key="meal.value" :label="meal.label" :value="meal.value" />
        </ElSelect>
        <div class="flex flex-wrap gap-2">
          <ElButton type="primary" native-type="submit" :icon="Search" class="h-9! px-3.5!">
            查询
          </ElButton>
          <ElButton :icon="RefreshRight" class="m-0! h-9! px-3.5!" @click="reset">
            重置
          </ElButton>
          <ElButton v-if="!browseOnly" type="primary" :icon="Plus" class="m-0! h-9! px-3.5!" :disabled="deletingRecipeId !== null" @click="openRecipeForm()">
            新增食谱
          </ElButton>
        </div>
      </form>

      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载食谱列表">
        <ElTable :data="rows" row-key="id" class="w-full" aria-label="食谱列表" stripe>
          <ElTableColumn v-if="!browseOnly" prop="id" label="ID" width="64" />
          <ElTableColumn label="食谱" min-width="260">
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
                    <Notebook />
                  </ElIcon>
                </ElAvatar>
                <div class="min-w-0 flex flex-col gap-1 leading-5">
                  <div class="min-w-0 flex items-baseline gap-1 text-xs">
                    <span v-if="$index === 0" class="flex-none">名称：</span>
                    <span class="min-w-0 flex-1 truncate text-[var(--ep-text-color-primary)] font-semibold" :title="row.recipeName">{{ row.recipeName || '--' }}</span>
                  </div>
                  <div class="min-w-0 flex items-baseline gap-1 text-xs">
                    <span v-if="$index === 0" class="flex-none">描述：</span>
                    <span class="min-w-0 flex-1 truncate text-[13px]" :title="row.description">{{ row.description || '--' }}</span>
                  </div>
                </div>
              </div>
            </template>
          </ElTableColumn>
          <ElTableColumn prop="mealLabel" label="餐次" width="90" align="center" />
          <ElTableColumn label="总热量（kcal）" min-width="144" align="right">
            <template #default="{ row }">
              <span class="tabular-nums">{{ formatNutrient(row.totalCalories) }}</span>
            </template>
          </ElTableColumn>
          <ElTableColumn label="适合人群" min-width="172" show-overflow-tooltip>
            <template #default="{ row }">
              {{ row.suitableCrowd || '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn label="烹饪步骤" min-width="220" show-overflow-tooltip>
            <template #default="{ row }">
              {{ row.cookingSteps || '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn label="状态" width="88" align="center">
            <template #default="{ row }">
              <ElTag v-if="row.statusLabel" :type="row.statusType" effect="light" round>
                {{ row.statusLabel }}
              </ElTag>
              <span v-else>—</span>
            </template>
          </ElTableColumn>
          <ElTableColumn v-if="!browseOnly" prop="createdAt" label="创建时间" width="176" />
          <ElTableColumn label="操作" :width="browseOnly ? 80 : 188" fixed="right" align="center">
            <template #default="{ row }">
              <div class="flex items-center justify-center gap-3">
                <ElButton type="primary" link :disabled="loading || deletingRecipeId !== null" :aria-label="`查看食谱 ${row.recipeName} 的详情`" @click="openRecipeDetail(row)">
                  详情
                </ElButton>
                <ElButton v-if="!browseOnly" type="primary" link class="m-0!" :disabled="loading || deletingRecipeId !== null" :aria-label="`编辑食谱 ${row.recipeName}`" @click="openRecipeForm(row)">
                  编辑
                </ElButton>
                <ElPopconfirm
                  v-if="!browseOnly"
                  :title="`确定删除食谱「${row.recipeName}」吗？`"
                  :width="280"
                  confirm-button-text="删除"
                  confirm-button-type="danger"
                  cancel-button-text="取消"
                  @confirm="handleRecipeDelete(row.id)"
                >
                  <template #reference>
                    <ElButton
                      type="danger"
                      link
                      class="m-0!"
                      :aria-label="`删除食谱 ${row.recipeName}`"
                      :disabled="loading || deletingRecipeId !== null"
                      :loading="deletingRecipeId === row.id"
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
              <span role="alert">食谱列表加载失败</span>
              <ElButton :icon="RefreshRight" class="h-9! px-3.5!" @click="refresh">
                重试
              </ElButton>
            </div>
            <div v-else-if="!loading" class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
              <span role="status">{{ hasFilters ? '没有符合条件的食谱' : '暂无食谱' }}</span>
              <ElButton v-if="hasFilters" class="h-9! px-3.5!" @click="reset">
                清除筛选
              </ElButton>
              <ElButton v-else-if="!browseOnly" type="primary" :icon="Plus" class="h-9! px-3.5!" @click="openRecipeForm()">
                新增食谱
              </ElButton>
            </div>
          </template>
        </ElTable>
      </div>

      <div v-if="total" class="flex flex-wrap items-center justify-between gap-3 p-4 text-sm text-[var(--ep-text-color-regular)]">
        <span role="status">共 {{ total }} 条食谱</span>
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

    <RecipeFormDialog v-if="!browseOnly" v-model="showFormDialog" :recipe="editingRecipe" @saved="handleRecipeSaved" />
    <RecipeDetailDialog v-model="showDetailDialog" :recipe="detailRecipe" :browse-only="browseOnly" @edit="editFromDetail" />
  </main>
</template>
