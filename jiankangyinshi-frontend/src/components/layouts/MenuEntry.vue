<script setup>
import * as icons from '@element-plus/icons-vue'
import { computed } from 'vue'

const props = defineProps({
  item: { type: Object, required: true },
})

const icon = computed(() => Object.hasOwn(icons, props.item.icon) ? icons[props.item.icon] : undefined)
</script>

<template>
  <el-sub-menu v-if="item.children?.length" :index="item.index">
    <template #title>
      <el-icon v-if="icon">
        <component :is="icon" />
      </el-icon>
      <span>{{ item.title }}</span>
    </template>
    <MenuEntry v-for="child in item.children" :key="child.index" :item="child" />
  </el-sub-menu>

  <el-menu-item v-else :index="item.index">
    <el-icon v-if="icon">
      <component :is="icon" />
    </el-icon>
    <template #title>
      {{ item.title }}
    </template>
  </el-menu-item>
</template>
