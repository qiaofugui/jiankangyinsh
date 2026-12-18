<script setup>
import { LineChart, PieChart } from 'echarts/charts'
import { GridComponent, LegendComponent, TooltipComponent } from 'echarts/components'
import { init, use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { onMounted, onUnmounted, useTemplateRef, watch } from 'vue'
import { isDark } from '~/composables/dark'

const props = defineProps({ option: { type: Object, required: true } })
use([LineChart, PieChart, GridComponent, LegendComponent, TooltipComponent, CanvasRenderer])

const container = useTemplateRef('container')
let chart
let observer

onMounted(() => {
  chart = init(container.value, isDark.value ? 'dark' : 'default')
  chart.setOption(props.option)
  observer = new ResizeObserver(() => chart.resize())
  observer.observe(container.value)
})
watch(() => props.option, option => chart.setOption(option, { notMerge: true }))
watch(isDark, dark => chart.setTheme(dark ? 'dark' : 'default'))
onUnmounted(() => {
  observer.disconnect()
  chart.dispose()
})
</script>

<template>
  <div ref="container" class="h-72 w-full" role="img" />
</template>
