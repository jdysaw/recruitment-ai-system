<!--
  通用箱线图组件（可复用）
  用于经验与薪资分布、多维数据分散情况展示
-->
<template>
  <div class="boxplot-chart-wrapper">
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
  categories: { type: Array, default: () => [] },   // X 轴类目
  data: { type: Array, default: () => [] },         // [[min, q1, median, q3, max], ...]
  title: { type: String, default: '' },
  height: { type: String, default: '400px' },
  loading: { type: Boolean, default: false }
})

const colors = getChartColors()

const chartOption = computed(() => {
  if (!props.categories.length || !props.data.length) return {}
  return {
    title: props.title ? {
      text: props.title,
      left: 'center',
      textStyle: { fontSize: 14 }
    } : undefined,
    tooltip: { trigger: 'item' },
    grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
    xAxis: {
      type: 'category',
      data: props.categories,
      axisLabel: { fontSize: 11 }
    },
    yAxis: { type: 'value' },
    series: [{
      type: 'boxplot',
      data: props.data,
      itemStyle: {
        color: colors[0],
        borderColor: '#224abe'
      }
    }]
  }
})
</script>

<style scoped>
.boxplot-chart-wrapper { width: 100%; }
</style>
