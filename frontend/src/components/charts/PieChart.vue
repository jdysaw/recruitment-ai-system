<!--
  通用饼图/环形图组件（可复用）
  用于学历分布、行业分布等场景
-->
<template>
  <div class="pie-chart-wrapper">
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
  data: { type: Array, default: () => [] },         // [{name, value}]
  title: { type: String, default: '' },
  rose: { type: Boolean, default: false },          // 是否南丁格尔玫瑰图
  height: { type: String, default: '400px' },
  loading: { type: Boolean, default: false }
})

const colors = getChartColors()

const chartOption = computed(() => {
  if (!props.data.length) return {}
  return {
    title: props.title ? {
      text: props.title,
      left: 'center',
      textStyle: { fontSize: 14 }
    } : undefined,
    tooltip: {
      trigger: 'item',
      formatter: '{b}: {c} ({d}%)'
    },
    legend: {
      orient: 'vertical',
      right: '5%',
      top: 'center',
      textStyle: { fontSize: 12 }
    },
    series: [{
      type: 'pie',
      radius: props.rose ? ['20%', '70%'] : ['40%', '70%'],
      center: ['40%', '50%'],
      roseType: props.rose ? 'area' : false,
      avoidLabelOverlap: true,
      itemStyle: { borderRadius: 6, borderColor: '#fff', borderWidth: 2 },
      label: { show: true, formatter: '{b}\n{d}%' },
      data: props.data.map((item, i) => ({
        ...item,
        itemStyle: { color: colors[i % colors.length] }
      }))
    }]
  }
})
</script>

<style scoped>
.pie-chart-wrapper { width: 100%; }
</style>
