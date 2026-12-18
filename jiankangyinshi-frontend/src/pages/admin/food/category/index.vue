<script setup>
import { Collection, Plus, RefreshRight } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { shallowRef, watch } from 'vue'
import { deleteFoodCategoryApi, getFoodCategoryTreeApi } from '~/apis/food-category'
import AddCategoryDialog from './AddCategoryDialog.vue'

const categories = shallowRef([])
const loadAttempt = shallowRef(0)
const loading = shallowRef(true)
const failed = shallowRef(false)
const showCategoryDialog = shallowRef(false)
const parentCategory = shallowRef(null)
const editingCategory = shallowRef(null)
const deletingCategoryId = shallowRef(null)

const statuses = new Map([
  [0, { label: '正常', type: 'success' }],
  [1, { label: '禁用', type: 'danger' }],
])

watch(loadAttempt, async (_, __, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())

  loading.value = true
  failed.value = false

  try {
    const tree = await getFoodCategoryTreeApi(signal)
    if (signal.aborted)
      return
    if (!Array.isArray(tree))
      throw new TypeError('食材分类响应格式异常')

    categories.value = tree
  }
  catch {
    if (!signal.aborted)
      failed.value = true
  }
  finally {
    if (!signal.aborted)
      loading.value = false
  }
}, { immediate: true })

function retry() {
  loadAttempt.value++
}

function openCategoryDialog(parent = null, category = null) {
  parentCategory.value = parent
  editingCategory.value = category
  showCategoryDialog.value = true
}

async function handleCategoryDelete(id) {
  if (loading.value || deletingCategoryId.value !== null)
    return

  deletingCategoryId.value = id

  try {
    await deleteFoodCategoryApi(id)
    ElMessage.success('分类删除成功')
    retry()
  }
  catch {
    // The request interceptor displays the error.
  }
  finally {
    deletingCategoryId.value = null
  }
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><Collection /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        食材分类
      </h1>
    </div>

    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="食材分类列表">
      <div class="flex flex-wrap items-center gap-3 p-4">
        <ElButton type="primary" :icon="Plus" class="h-9! px-3.5!" @click="openCategoryDialog()">
          新增分类
        </ElButton>
      </div>
      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载食材分类">
        <ElTable
          :data="categories"
          :indent="24"
          row-key="id"
          class="w-full"
          aria-label="食材分类树形表格"
          stripe
        >
          <ElTableColumn prop="categoryName" label="分类名称" min-width="180" />
          <ElTableColumn label="排序" width="72" align="center">
            <template #default="{ row }">
              {{ row.sort ?? '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn label="描述" min-width="220" show-overflow-tooltip>
            <template #default="{ row }">
              {{ row.description || '—' }}
            </template>
          </ElTableColumn>
          <ElTableColumn label="状态" width="88">
            <template #default="{ row }">
              <ElTag v-if="statuses.has(row.status)" :type="statuses.get(row.status)?.type" effect="light" round>
                {{ statuses.get(row.status)?.label }}
              </ElTag>
              <span v-else>—</span>
            </template>
          </ElTableColumn>
          <ElTableColumn label="操作" width="224" fixed="right" align="center">
            <template #default="{ row }">
              <div class="flex items-center justify-center gap-3">
                <ElButton
                  type="primary"
                  link
                  :aria-label="`编辑分类 ${row.categoryName}`"
                  :disabled="loading || deletingCategoryId !== null"
                  @click="openCategoryDialog(null, row)"
                >
                  编辑
                </ElButton>
                <ElButton
                  type="primary"
                  link
                  class="m-0!"
                  :aria-label="`为分类 ${row.categoryName} 新增子级`"
                  :disabled="loading || deletingCategoryId !== null"
                  @click="openCategoryDialog(row)"
                >
                  新增子级
                </ElButton>
                <ElPopconfirm
                  :title="`确定删除分类「${row.categoryName}」吗？`"
                  :width="280"
                  confirm-button-text="删除"
                  confirm-button-type="danger"
                  cancel-button-text="取消"
                  @confirm="handleCategoryDelete(row.id)"
                >
                  <template #reference>
                    <ElButton
                      type="danger"
                      link
                      class="m-0!"
                      :aria-label="`删除分类 ${row.categoryName}`"
                      :disabled="loading || deletingCategoryId !== null"
                      :loading="deletingCategoryId === row.id"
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
              <span role="alert">食材分类加载失败</span>
              <ElButton :icon="RefreshRight" class="h-9! px-3.5!" @click="retry">
                重试
              </ElButton>
            </div>
            <div v-else-if="!loading" class="grid min-h-40 place-items-center" role="status">
              暂无食材分类
            </div>
          </template>
        </ElTable>
      </div>
    </section>

    <AddCategoryDialog
      v-model="showCategoryDialog"
      :parent="parentCategory"
      :category="editingCategory"
      :statuses="statuses"
      @saved="retry"
    />
  </main>
</template>
