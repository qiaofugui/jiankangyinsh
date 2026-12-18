<script setup>
import { useAuthStore } from '~/stores/auth'
import AccountDropdown from '../AccountDropdown.vue'
import HeaderMenu from '../HeaderMenu.vue'

const auth = useAuthStore()
</script>

<template>
  <header class="flex items-center gap-2 border-0 border-b border-gray-200 border-solid px-4">
    <div class="flex-1 font-semibold">
      HealthyDiet
    </div>
    <HeaderMenu :items="auth.menuItems" class="min-w-0 w-auto! flex-initial justify-center border-b-0!" />
    <div class="flex flex-1 justify-end">
      <AccountDropdown />
    </div>
  </header>
</template>
