<script setup>
defineOptions({ inheritAttrs: false })

defineProps({
  total: { type: Number, required: true },
  pageSizes: { type: Array, default: () => [10, 20, 50] },
})

const currentPage = defineModel('currentPage', { type: Number, required: true })
const pageSize = defineModel('pageSize', { type: Number, required: true })
</script>

<template>
  <ElPagination
    v-model:current-page="currentPage"
    v-model:page-size="pageSize"
    class="flex-wrap gap-y-2"
    background
    layout="sizes, prev, pager, next"
    :page-sizes="pageSizes"
    :pager-count="5"
    :total="total"
    v-bind="$attrs"
  />
</template>
