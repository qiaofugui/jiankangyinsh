<script setup>
import { Delete, RefreshRight } from '@element-plus/icons-vue'
import { computed, shallowRef, watch } from 'vue'
import { getFoodInfoListApi } from '~/apis/food-info'
import { ingredientUnits } from './recipe-options'

const props = defineProps({
  index: { type: Number, required: true },
  selectedIds: { type: Set, required: true },
  disabled: Boolean,
})
const emit = defineEmits(['remove'])
const item = defineModel('item', { type: Object, required: true })

const query = shallowRef({ pageNum: 1, pageSize: 20 })
const foods = shallowRef([])
const total = shallowRef(0)
const loading = shallowRef(true)
const failed = shallowRef(false)

const hasMore = computed(() => foods.value.length < total.value)
const options = computed(() => {
  if (item.value.foodId == null || foods.value.some(food => food.id === item.value.foodId))
    return foods.value

  return [...foods.value, { id: item.value.foodId, foodName: item.value.foodName, status: 0 }]
})
const foodRules = [{ required: true, message: '请选择食材', trigger: 'change' }]
const amountRules = [
  { required: true, message: '请输入数量', trigger: ['blur', 'change'] },
  { type: 'number', min: 0.01, max: 99999999.99, message: '数量需大于 0', trigger: ['blur', 'change'] },
]
const unitRules = [{ required: true, message: '请选择单位', trigger: 'change' }]
const unitValues = new Set(ingredientUnits.map(unit => unit.value))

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
      throw new TypeError('食材列表响应格式异常')

    foods.value = params.pageNum === 1 ? page.records : [...foods.value, ...page.records]
    total.value = page.total
  }
  catch {
    if (!signal.aborted) {
      if (params.pageNum === 1) {
        foods.value = []
        total.value = 0
      }
      failed.value = true
    }
  }
  finally {
    if (!signal.aborted)
      loading.value = false
  }
}, { immediate: true })

function searchFoods(keyword) {
  query.value = { pageNum: 1, pageSize: 20, keyword: keyword.trim() || undefined }
}

function selectFood(id) {
  const food = options.value.find(food => food.id === id)
  if (!food) {
    item.value = { ...item.value, foodId: undefined, foodName: '' }
    return
  }
  if (food.status !== 0 || (props.selectedIds.has(id) && id !== item.value.foodId))
    return

  item.value = { ...item.value, foodId: food.id, foodName: food.foodName }
}

function updateField(field, value) {
  item.value = { ...item.value, [field]: value }
}

function loadMore() {
  if (!loading.value && !failed.value && hasMore.value)
    query.value = { ...query.value, pageNum: query.value.pageNum + 1 }
}

function retry() {
  query.value = { ...query.value }
}
</script>

<template>
  <div class="grid grid-cols-[minmax(0,1fr)_140px_120px_76px] items-start gap-3 px-3 py-3">
    <ElFormItem :prop="`items.${index}.foodId`" :rules="foodRules" class="min-w-0 mb-2!">
      <ElSelect
        :model-value="item.foodId"
        :disabled="disabled"
        :loading="loading"
        :remote-method="searchFoods"
        :reserve-keyword="false"
        :aria-label="`第 ${index + 1} 行食材`"
        aria-required="true"
        placeholder="请选择食材"
        class="w-full"
        filterable
        remote
        clearable
        @update:model-value="selectFood"
      >
        <ElOption
          v-for="food in options"
          :key="food.id"
          :value="food.id"
          :label="food.foodName"
          :disabled="food.status !== 0 || (selectedIds.has(food.id) && food.id !== item.foodId)"
        >
          <div class="flex items-center justify-between gap-4">
            <span class="truncate">{{ food.foodName }}</span>
            <span class="text-xs text-[var(--ep-text-color-secondary)]">{{ food.status !== 0 ? '已禁用' : selectedIds.has(food.id) && food.id !== item.foodId ? '已添加' : food.categoryName }}</span>
          </div>
        </ElOption>
        <template #empty>
          <p class="m-0 p-4 text-center text-sm text-[var(--ep-text-color-regular)]" role="status">
            {{ loading ? '正在加载食材' : failed ? '食材加载失败，请重试' : '暂无匹配食材' }}
          </p>
        </template>
        <template #footer>
          <div class="flex flex-wrap items-center justify-between gap-2 text-xs text-[var(--ep-text-color-regular)]">
            <span v-if="failed" role="alert">食材加载失败</span>
            <span v-else>已加载 {{ foods.length }} / {{ total }} 种食材</span>
            <ElButton v-if="failed" type="primary" link :icon="RefreshRight" :disabled="disabled || loading" @click="retry">
              重试
            </ElButton>
            <ElButton v-else-if="hasMore" type="primary" link :loading="loading" :disabled="disabled" @click="loadMore">
              加载更多
            </ElButton>
          </div>
        </template>
      </ElSelect>
    </ElFormItem>
    <ElFormItem :prop="`items.${index}.amount`" :rules="amountRules" class="min-w-0 mb-2!">
      <ElInputNumber
        :model-value="item.amount"
        :min="0.01"
        :max="99999999.99"
        :precision="2"
        :step="0.01"
        :disabled="disabled"
        :aria-label="`第 ${index + 1} 行数量`"
        aria-required="true"
        controls-position="right"
        class="w-full!"
        @update:model-value="updateField('amount', $event)"
      />
    </ElFormItem>
    <ElFormItem :prop="`items.${index}.unit`" :rules="unitRules" class="min-w-0 mb-2!">
      <ElSelect :model-value="item.unit" :disabled="disabled" :aria-label="`第 ${index + 1} 行单位`" aria-required="true" class="w-full" @update:model-value="updateField('unit', $event)">
        <ElOption v-if="item.unit && !unitValues.has(item.unit)" :label="item.unit" :value="item.unit" />
        <ElOption v-for="unit in ingredientUnits" :key="unit.value" :label="unit.label" :value="unit.value" />
      </ElSelect>
    </ElFormItem>
    <ElButton type="danger" :icon="Delete" :disabled="disabled" :aria-label="`删除第 ${index + 1} 行食材`" class="m-0! px-2!" plain @click="emit('remove')">
      删除
    </ElButton>
  </div>
</template>
