<script setup>
import { useRoute } from 'vue-router'
import MenuEntry from './MenuEntry.vue'

defineProps({
  items: { type: Array, required: true },
})

const route = useRoute()
</script>

<template>
  <el-menu
    router
    mode="horizontal"
    :ellipsis="false"
    :default-active="route.path"
    class="header-menu"
  >
    <MenuEntry v-for="item in items" :key="item.index" :item="item" />
  </el-menu>
</template>

<style scoped>
.header-menu {
  width: 100%;
  height: auto;
  flex-wrap: wrap;
}

.header-menu > :deep(.el-menu-item),
.header-menu > :deep(.el-sub-menu) {
  height: var(--el-menu-horizontal-height);
}
</style>
