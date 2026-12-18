<script setup>
import { useRoute } from 'vue-router'
import AccountDropdown from './AccountDropdown.vue'

const route = useRoute()
</script>

<template>
  <header class="h-14 flex items-center justify-between border-0 border-b border-gray-200 border-solid px-4">
    <div class="text-sm text-gray-500">
      {{ route.meta.title }}
    </div>
    <AccountDropdown />
  </header>
</template>
