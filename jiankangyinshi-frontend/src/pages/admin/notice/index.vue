<script setup>
import { Bell, Plus, RefreshRight, Search } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, ref, shallowRef, watch } from 'vue'
import { addNoticeApi, deleteNoticeApi, getNoticeApi, getNoticeListApi, updateNoticeApi } from '~/apis/notice'

const query = shallowRef({ pageNum: 1, pageSize: 10 })
const result = shallowRef(null)
const keyword = ref('')
const status = ref()
const dialog = shallowRef(null)
const form = ref({})
const saving = ref(false)
const ready = ref(false)
const deleting = ref(null)
const types = { notice: '通知', feature: '功能更新', tip: '提示', warning: '警告' }

watch(dialog, async (action, _, onCleanup) => {
  ready.value = false
  if (!action)
    return
  if (action.mode === 'add') {
    form.value = { title: '', content: '', noticeType: 'notice', status: 0, sort: 0 }
    ready.value = true
    return
  }
  const controller = new AbortController()
  onCleanup(() => controller.abort())
  try {
    const notice = await getNoticeApi(action.id, controller.signal)
    if (controller.signal.aborted)
      return
    if (!notice) {
      ElMessage.warning('公告不存在')
      dialog.value = null
      return
    }
    form.value = notice
    ready.value = true
  }
  catch {
    if (!controller.signal.aborted)
      dialog.value = null
  }
})

function search() {
  query.value = { pageNum: 1, pageSize: query.value.pageSize, keyword: keyword.value.trim() || undefined, status: status.value ?? undefined }
}

function reset() {
  keyword.value = ''
  status.value = undefined
  search()
}

async function save() {
  if (saving.value || !ready.value)
    return
  const { title, content, noticeType, status, sort } = form.value
  if (!title?.trim() || !content?.trim() || !noticeType || status == null || !Number.isInteger(sort)) {
    ElMessage.warning('请填写标题、内容、类型、状态和整数排序值')
    return
  }
  saving.value = true
  try {
    const data = { title: title.trim(), content, noticeType, status, sort }
    if (dialog.value.mode === 'edit')
      await updateNoticeApi({ ...data, id: dialog.value.id })
    else
      await addNoticeApi(data)
    ElMessage.success('保存成功')
    dialog.value = null
    changePage(query.value.pageNum)
  }
  catch {
    // 请求失败时保留表单。
  }
  finally {
    saving.value = false
  }
}

async function remove(id) {
  if (deleting.value != null)
    return
  deleting.value = id
  try {
    await deleteNoticeApi(id)
    ElMessage.success('删除成功')
    changePage(query.value.pageNum)
  }
  catch {
    // 请求错误由拦截器提示。
  }
  finally {
    deleting.value = null
  }
}
const loading = shallowRef(true)
const failed = shallowRef(false)
const total = computed(() => result.value?.total ?? 0)

watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())
  failed.value = false
  loading.value = true
  try {
    const page = await getNoticeListApi(params, signal)
    if (signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new TypeError('系统公告列表响应格式异常')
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
  query.value = { ...query.value, pageNum: 1, pageSize }
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><Bell /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        系统公告
      </h1>
    </div>
    <section class="min-w-0 overflow-hidden border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="系统公告列表">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElInput v-model="keyword" clearable placeholder="公告标题" aria-label="公告标题" :prefix-icon="Search" class="[--ep-component-size:36px] min-w-0 flex-[0_1_260px]" />
        <ElSelect v-model="status" clearable placeholder="全部状态" aria-label="公告状态" class="[--ep-component-size:36px] w-36!">
          <ElOption label="正常" :value="0" /><ElOption label="关闭" :value="1" />
        </ElSelect>
        <div class="flex flex-wrap gap-2">
          <ElButton type="primary" native-type="submit" :icon="Search" class="h-9! px-3.5!">
            查询
          </ElButton>
          <ElButton :icon="RefreshRight" class="m-0! h-9! px-3.5!" @click="reset">
            重置
          </ElButton>
          <ElButton type="primary" :icon="Plus" class="m-0! h-9! px-3.5!" @click="dialog = { mode: 'add' }">
            新增公告
          </ElButton>
        </div>
      </form>
      <ElTable v-loading="loading" :data="result?.records ?? []" row-key="id" stripe element-loading-text="正在加载系统公告">
        <ElTableColumn prop="title" label="公告标题" min-width="200" show-overflow-tooltip />
        <ElTableColumn label="类型" width="110">
          <template #default="{ row }">
            {{ types[row.noticeType] ?? row.noticeType }}
          </template>
        </ElTableColumn>
        <ElTableColumn label="状态" width="88">
          <template #default="{ row }">
            <ElTag v-if="[0, 1].includes(row.status)" :type="row.status === 0 ? 'success' : 'info'" effect="light" round>
              {{ row.status === 0 ? '正常' : '关闭' }}
            </ElTag>
            <span v-else>—</span>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="sort" label="排序" width="80" />
        <ElTableColumn prop="createTime" label="创建时间" width="176" />
        <ElTableColumn prop="updateTime" label="更新时间" width="176" />
        <ElTableColumn label="操作" fixed="right" width="165">
          <template #default="{ row }">
            <ElButton link type="primary" @click="dialog = { mode: 'detail', id: row.id }">
              详情
            </ElButton>
            <ElButton link type="primary" @click="dialog = { mode: 'edit', id: row.id }">
              编辑
            </ElButton>
            <ElPopconfirm title="确定删除这条公告？" @confirm="remove(row.id)">
              <template #reference>
                <ElButton link type="danger" :disabled="deleting != null">
                  删除
                </ElButton>
              </template>
            </ElPopconfirm>
          </template>
        </ElTableColumn>
        <template #empty>
          <div class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
            <template v-if="failed">
              <span role="alert">系统公告加载失败</span>
              <ElButton :icon="RefreshRight" @click="changePage(query.pageNum)">
                重试
              </ElButton>
            </template>
            <span v-else-if="!loading" role="status">暂无系统公告</span>
          </div>
        </template>
      </ElTable>
      <div v-if="total" class="flex flex-wrap items-center justify-between gap-3 p-4 text-sm text-[var(--ep-text-color-regular)]">
        <span role="status">共 {{ total }} 条系统公告</span>
        <AppPagination :current-page="query.pageNum" :page-size="query.pageSize" :total="total" :disabled="loading" @update:current-page="changePage" @update:page-size="changePageSize" />
      </div>
    </section>
    <ElDialog :model-value="!!dialog" :title="{ add: '新增公告', edit: '编辑公告', detail: '公告详情' }[dialog?.mode]" width="min(760px, calc(100% - 32px))" append-to-body :show-close="!saving" :close-on-click-modal="false" :close-on-press-escape="!saving" @update:model-value="dialog = null">
      <ElSkeleton v-if="!ready" animated :rows="3" />
      <template v-else-if="dialog?.mode === 'detail'">
        <h3>{{ form.title }}</h3>
        <p class="text-sm text-[var(--ep-text-color-secondary)]">
          类型：{{ types[form.noticeType] ?? form.noticeType }} · 状态：{{ ['正常', '关闭'][form.status] ?? '—' }} · 排序：{{ form.sort ?? '—' }}
        </p>
        <p class="text-xs text-[var(--ep-text-color-secondary)]">
          创建时间：{{ form.createTime || '—' }}
        </p>
        <p class="whitespace-pre-wrap break-words">
          {{ form.content }}
        </p>
      </template>
      <ElForm v-else :model="form" label-width="80px" class="grid gap-x-4 sm:grid-cols-3" :disabled="saving" @submit.prevent="save">
        <ElFormItem label="公告标题" class="sm:col-span-3" required>
          <ElInput v-model="form.title" placeholder="请输入公告标题" />
        </ElFormItem>
        <ElFormItem label="公告内容" class="sm:col-span-3" required>
          <ElInput v-model="form.content" placeholder="请输入公告内容" type="textarea" :rows="6" />
        </ElFormItem>
        <ElFormItem label="公告类型" required>
          <ElSelect v-model="form.noticeType">
            <ElOption v-for="(label, value) in types" :key="value" :label="label" :value="value" />
          </ElSelect>
        </ElFormItem>
        <ElFormItem label="状态" required>
          <ElRadioGroup v-model="form.status">
            <ElRadio :value="0" class="mr-3!">
              正常
            </ElRadio><ElRadio :value="1">
              关闭
            </ElRadio>
          </ElRadioGroup>
        </ElFormItem>
        <ElFormItem label="排序" required>
          <ElInputNumber v-model="form.sort" class="w-full!" controls-position="right" :precision="0" />
        </ElFormItem>
      </ElForm>
      <template #footer>
        <ElButton :disabled="saving" @click="dialog = null">
          {{ dialog?.mode === 'detail' ? '关闭' : '取消' }}
        </ElButton>
        <ElButton v-if="dialog && dialog.mode !== 'detail'" type="primary" :loading="saving" :disabled="!ready" @click="save">
          保存
        </ElButton>
      </template>
    </ElDialog>
  </main>
</template>
