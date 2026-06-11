<!--
  通用折线图组件（可复用）
  用于趋势分析、KDE 曲线等场景
-->
<template>
  <div class="line-chart-wrapper">
    <v-chart
      :option="chartOption"
      :loading="loading"
      autoresize
      :style="{ height }"
    />
  </div>
</template>

<script setup>
import { computed } from 'vue'
import VChart from 'vue-echarts'
import { registerECharts } from './useECharts.js'
import { getChartColors } from '@/utils'

registerECharts()

const props = defineProps({
  categories: { type: Array, default: () => [] },
  series: { type: Array, default: () => [] },       // [{name, data, smooth, areaStyle}]
  title: { type: String, default: '' },
  height: { type: String, default: '400px' },
  loading: { type: Boolean, default: false }
})

const colors = getChartColors()

const chartOption = computed(() => {
  if (!props.categories.length || !props.series.length) return {}
  return {
    title: props.title ? {
      text: props.title,
      left: 'center',
      textStyle: { fontSize: 14 }
    } : undefined,
    tooltip: { trigger: 'axis' },
    legend: {
      data: props.series.map(s => s.name),
      top: props.title ? 30 : 0
    },
    grid: { left: '3%', right: '4%', bottom: '12%', top: '18%', containLabel: true },
    xAxis: {
      type: 'category',
      data: props.categories,
      boundaryGap: false
    },
    yAxis: { type: 'value' },
    dataZoom: [{ type: 'inside' }],
    series: props.series.map((s, i) => ({
      name: s.name,
      type: 'line',
      data: s.data,
      smooth: s.smooth !== false,
      areaStyle: s.areaStyle || undefined,
      lineStyle: { color: colors[i % colors.length], width: 2 },
      symbol: s.symbol || 'circle',
      symbolSize: s.symbolSize || 6
    }))
  }
})
</script>

<style scoped>
.line-chart-wrapper { width: 100%; }
</style>
