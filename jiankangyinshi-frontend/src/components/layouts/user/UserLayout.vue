<script setup>
import UserHeaderMenu from './UserHeaderMenu.vue'
</script>

<template>
  <UserHeaderMenu />
  <div class="user-main" w="full" py="4">
    <RouterView />
  </div>
</template>

<style scoped>
.user-main {
  min-height: calc(100vh - var(--ep-menu-item-height) * 3);
}
</style>
