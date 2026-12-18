<script setup>
import { Plus } from '@element-plus/icons-vue'
import { computed } from 'vue'
import RecipeIngredientRow from './RecipeIngredientRow.vue'

defineProps({ disabled: Boolean })
const items = defineModel({ type: Array, required: true })
let nextRowKey = 0

const selectedIds = computed(() => new Set(items.value.map(item => item.foodId).filter(id => id != null)))

function addItem() {
  items.value = [...items.value, { rowKey: ++nextRowKey, foodId: undefined, foodName: '', amount: 100, unit: 'g' }]
}

function updateItem(rowKey, value) {
  items.value = items.value.map(item => item.rowKey === rowKey ? value : item)
}

function removeItem(rowKey) {
  items.value = items.value.filter(item => item.rowKey !== rowKey)
}
</script>

<template>
  <section class="min-w-0 pb-5" aria-label="食材清单">
    <div class="mb-3 flex flex-wrap items-center justify-between gap-3">
      <span class="text-sm text-[var(--ep-text-color-regular)]">食材清单</span>
      <ElButton type="primary" :icon="Plus" :disabled="disabled" plain @click="addItem">
        添加食材
      </ElButton>
    </div>

    <div v-if="items.length" class="overflow-x-auto rounded-lg">
      <div class="min-w-[600px] border border-[var(--ep-border-color-lighter)] rounded-lg border-solid">
        <div class="grid grid-cols-[minmax(0,1fr)_140px_120px_76px] gap-3 rounded-t-lg bg-[var(--ep-fill-color-light)] px-3 py-2 text-sm text-[var(--ep-text-color-regular)]">
          <span><span class="mr-1 text-[var(--ep-color-danger)]" aria-hidden="true">*</span>食材<span class="sr-only">（必填）</span></span>
          <span><span class="mr-1 text-[var(--ep-color-danger)]" aria-hidden="true">*</span>数量<span class="sr-only">（必填）</span></span>
          <span><span class="mr-1 text-[var(--ep-color-danger)]" aria-hidden="true">*</span>单位<span class="sr-only">（必填）</span></span>
          <span class="text-center">操作</span>
        </div>
        <RecipeIngredientRow
          v-for="(item, index) in items"
          :key="item.rowKey"
          :item="item"
          :index="index"
          :selected-ids="selectedIds"
          :disabled="disabled"
          @update:item="updateItem(item.rowKey, $event)"
          @remove="removeItem(item.rowKey)"
        />
      </div>
    </div>
    <p v-else class="m-0 border border-[var(--ep-border-color)] rounded-lg border-dashed p-4 text-center text-sm text-[var(--ep-text-color-regular)]">
      暂未添加食材，点击“添加食材”增加一行
    </p>
  </section>
</template>
