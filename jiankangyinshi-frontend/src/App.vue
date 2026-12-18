<script setup>
import zhCn from 'element-plus/es/locale/lang/zh-cn'
import 'dayjs/locale/zh-cn'
</script>

<template>
  <el-config-provider namespace="ep" :locale="zhCn">
    <RouterView />
  </el-config-provider>
</template>
