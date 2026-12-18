<script setup>
import { useAuthStore } from '~/stores/auth'
import SideMenu from '../SideMenu.vue'

const auth = useAuthStore()
</script>

<template>
  <SideMenu :items="auth.menuItems" />
</template>
