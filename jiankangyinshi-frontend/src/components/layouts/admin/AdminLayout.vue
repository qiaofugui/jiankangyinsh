<script setup>
import AdminSide from './AdminSide.vue'
</script>

<template>
  <div class="admin-shell">
    <AdminSide />
    <div class="admin-main">
      <BaseHeader />
      <div class="admin-content">
        <RouterView />
      </div>
    </div>
  </div>
</template>

<style scoped>
.admin-shell {
  display: flex;
  height: 100vh;
  overflow: hidden;
}

/* 右侧区域：header 在上，页面内容在下面 */
.admin-main {
  display: flex;
  flex: 1;
  flex-direction: column;
  min-width: 0;
}

.admin-content {
  flex: 1;
  min-height: 0;
  overflow: auto;
  /* padding: 1rem; */
}
</style>
