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
    :default-active="route.path"
  >
    <div class="h-14 flex items-center justify-center border-0 border-b border-gray-200 border-solid">
      HealthyDiet
    </div>
    <MenuEntry v-for="item in items" :key="item.index" :item="item" />
  </el-menu>
</template>
