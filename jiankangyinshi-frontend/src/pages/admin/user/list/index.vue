<script setup>
import { Plus, RefreshRight, Search, User } from '@element-plus/icons-vue'
import { ElMessage } from 'element-plus'
import { computed, reactive, shallowRef, watch } from 'vue'
import { deleteUserApi, getUserListApi } from '~/apis/user'
import AddUserDialog from './AddUserDialog.vue'
import ResetPasswordDialog from './ResetPasswordDialog.vue'

const filters = reactive({ keyword: '', status: undefined })
const query = shallowRef({ pageNum: 1, pageSize: 10 })
const result = shallowRef(null)
const loading = shallowRef(true)
const failed = shallowRef(false)
const showUserDialog = shallowRef(false)
const editingUser = shallowRef(null)
const deletingUserId = shallowRef(null)
const resetPasswordUser = shallowRef(null)

const roleNames = new Map([['ADMIN', '管理员'], ['USER', '普通用户']])
const genderNames = new Map([[1, '男'], [2, '女']])
const statuses = new Map([
  [0, { label: '正常', type: 'success' }],
  [1, { label: '禁用', type: 'danger' }],
])

const rows = computed(() => (result.value?.records ?? []).map((user) => {
  const name = user.nickname?.trim() || user.username

  return {
    ...user,
    name,
    initial: Array.from(name)[0],
    genderLabel: genderNames.get(user.gender ?? 0) ?? '—',
    roleLabels: user.roles.map(role => roleNames.get(role.toUpperCase()) ?? role),
    statusLabel: statuses.get(user.status),
    createdAt: user.createTime?.replace('T', ' ').slice(0, 19) || '—',
  }
}))
const total = computed(() => result.value?.total ?? 0)
const hasFilters = computed(() => Boolean(query.value.keyword) || query.value.status !== undefined)

watch(query, async (params, _, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  onCleanup(() => controller.abort())

  loading.value = true
  failed.value = false

  try {
    const page = await getUserListApi(params, signal)
    if (signal.aborted)
      return
    if (!Array.isArray(page?.records) || !Number.isSafeInteger(page.total) || page.total < 0)
      throw new Error('用户列表响应格式异常')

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
    keyword: filters.keyword?.trim() || undefined,
    status: filters.status,
  }
}

function reset() {
  filters.keyword = ''
  filters.status = undefined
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

function openUserDialog(user = null) {
  editingUser.value = user
  showUserDialog.value = true
}

function handleUserSaved() {
  if (editingUser.value)
    refresh()
  else
    changePage(1)
}

async function handleUserDelete(id) {
  if (loading.value || deletingUserId.value !== null)
    return

  deletingUserId.value = id

  try {
    await deleteUserApi(id)
    ElMessage.success('用户删除成功')
    refresh()
  }
  catch {
    // The request interceptor displays the error.
  }
  finally {
    deletingUserId.value = null
  }
}
</script>

<template>
  <main class="grid min-w-0 gap-5 p-[clamp(0px,1.4vw,16px)]">
    <div class="flex items-center gap-3 text-[var(--ep-text-color-primary)]">
      <span class="grid h-11 w-11 flex-none place-items-center rounded-xl bg-[var(--ep-color-primary-light-9)] text-[var(--ep-color-primary)]" aria-hidden="true">
        <ElIcon :size="24"><User /></ElIcon>
      </span>
      <h1 class="m-0 text-2xl leading-snug">
        用户列表
      </h1>
    </div>

    <section class="min-w-0 border border-[var(--ep-border-color-light)] rounded-xl border-solid bg-[var(--ep-bg-color)]" aria-label="用户查询结果">
      <form class="flex flex-wrap items-center gap-3 p-4" @submit.prevent="search">
        <ElInput
          v-model="filters.keyword"
          :prefix-icon="Search"
          placeholder="用户名、昵称或手机号"
          aria-label="关键词"
          class="[--ep-component-size:36px] min-w-0 flex-[0_1_280px]"
          clearable
        />
        <ElSelect
          v-model="filters.status"
          placeholder="全部状态"
          aria-label="账号状态"
          clearable
          :value-on-clear="() => undefined"
          class="[--ep-component-size:36px] min-w-0 flex-[0_1_144px]"
        >
          <ElOption v-for="[value, status] in statuses" :key="value" :label="status.label" :value="value" />
        </ElSelect>
        <div class="flex flex-wrap gap-2">
          <ElButton type="primary" native-type="submit" :icon="Search" class="h-9! px-3.5!">
            查询
          </ElButton>
          <ElButton :icon="RefreshRight" class="m-0! h-9! px-3.5!" @click="reset">
            重置
          </ElButton>
          <ElButton type="primary" :icon="Plus" class="m-0! h-9! px-3.5!" @click="openUserDialog()">
            新增用户
          </ElButton>
        </div>
      </form>

      <div v-loading="loading" :aria-busy="loading" element-loading-text="正在加载用户列表">
        <ElTable
          :data="rows"
          row-key="id"
          class="w-full"
          aria-label="用户列表"
          stripe
        >
          <ElTableColumn prop="id" label="ID" width="60" />
          <ElTableColumn label="用户" min-width="176">
            <template #default="{ row, $index }">
              <div class="flex items-center gap-2.5">
                <ElAvatar class="flex-none font-semibold bg-[var(--ep-color-primary-light-9)]! text-[var(--ep-color-primary)]!" :size="36" :src="row.avatar || undefined" alt="" aria-hidden="true">
                  {{ row.initial }}
                </ElAvatar>
                <div class="min-w-0 flex flex-col gap-0.5 leading-5">
                  <div class="min-w-0 flex items-baseline gap-1 text-xs">
                    <span v-if="$index === 0" class="flex-none">昵 &nbsp; 称：</span>
                    <span class="min-w-0 flex-1 truncate text-[var(--ep-text-color-primary)] font-semibold" :title="row.name">{{ row.name || '--' }}</span>
                  </div>
                  <div class="min-w-0 flex items-baseline gap-1 text-xs">
                    <span v-if="$index === 0" class="flex-none">用户名：</span>
                    <span class="min-w-0 flex-1 truncate text-[13px]" :title="row.username">{{ row.username || '--' }}</span>
                  </div>
                </div>
              </div>
            </template>
          </ElTableColumn>
          <ElTableColumn label="联系方式" min-width="176">
            <template #default="{ row, $index }">
              <div class="min-w-0 flex flex-col gap-0.5 leading-5">
                <div class="min-w-0 flex items-baseline gap-1 text-xs">
                  <span v-if="$index === 0" class="flex-none">手机号：</span>
                  <span class="min-w-0 flex-1 truncate" :title="row.phone">{{ row.phone || '--' }}</span>
                </div>
                <div class="min-w-0 flex items-baseline gap-1 text-xs">
                  <span v-if="$index === 0" class="flex-none">邮 &nbsp; 箱：</span>
                  <span class="min-w-0 flex-1 truncate text-[13px]" :title="row.email">{{ row.email || '--' }}</span>
                </div>
              </div>
            </template>
          </ElTableColumn>
          <ElTableColumn prop="genderLabel" label="性别" width="70" />
          <ElTableColumn label="角色" min-width="116">
            <template #default="{ row }">
              <div v-if="row.roleLabels.length" class="flex flex-wrap gap-1">
                <ElTag v-for="role in row.roleLabels" :key="role" size="small" type="info" effect="plain">
                  {{ role }}
                </ElTag>
              </div>
              <span v-else>—</span>
            </template>
          </ElTableColumn>
          <ElTableColumn label="账号状态" width="100">
            <template #default="{ row }">
              <ElTag v-if="row.statusLabel" :type="row.statusLabel.type" effect="light" round>
                {{ row.statusLabel.label }}
              </ElTag>
              <span v-else>—</span>
            </template>
          </ElTableColumn>
          <ElTableColumn prop="createdAt" label="创建时间" width="176" />
          <ElTableColumn label="操作" width="196" fixed="right" align="center">
            <template #default="{ row }">
              <div class="flex items-center justify-center gap-3">
                <ElButton type="primary" link :aria-label="`编辑用户 ${row.username}`" @click="openUserDialog(row)">
                  编辑
                </ElButton>
                <ElButton
                  type="primary"
                  link
                  class="m-0!"
                  :aria-label="`重置用户 ${row.username} 的密码`"
                  :disabled="loading || deletingUserId === row.id"
                  @click="resetPasswordUser = row"
                >
                  重置密码
                </ElButton>
                <ElPopconfirm
                  :title="`确定删除用户「${row.username}」吗？`"
                  :width="240"
                  confirm-button-text="删除"
                  confirm-button-type="danger"
                  cancel-button-text="取消"
                  @confirm="handleUserDelete(row.id)"
                >
                  <template #reference>
                    <ElButton
                      type="danger"
                      link
                      class="m-0!"
                      :aria-label="`删除用户 ${row.username}`"
                      :disabled="loading || deletingUserId !== null"
                      :loading="deletingUserId === row.id"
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
              <span role="alert">用户列表加载失败</span>
              <ElButton :icon="RefreshRight" class="h-9! px-3.5!" @click="refresh">
                重试
              </ElButton>
            </div>
            <div v-else-if="!loading" class="grid min-h-40 content-center justify-items-center gap-2.5 leading-6">
              <span role="status">{{ hasFilters ? '没有符合条件的用户' : '暂无用户' }}</span>
              <ElButton v-if="hasFilters" class="h-9! px-3.5!" @click="reset">
                清除筛选
              </ElButton>
            </div>
          </template>
        </ElTable>
      </div>

      <div v-if="total" class="flex flex-wrap items-center justify-between gap-3 p-4 text-sm text-[var(--ep-text-color-regular)]">
        <span role="status">共 {{ total }} 位用户</span>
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

    <AddUserDialog
      v-model="showUserDialog"
      :user="editingUser"
      :gender-names="genderNames"
      :role-names="roleNames"
      :statuses="statuses"
      @saved="handleUserSaved"
    />
    <ResetPasswordDialog v-model="resetPasswordUser" />
  </main>
</template>
