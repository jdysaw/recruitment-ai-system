<!--
  通用horizontal bar 柱状图组件（可复用）
  用于城市薪酬 Top N 等场景
-->
<template>
  <div class="horizontal-bar-wrapper">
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
  categories: { type: Array, default: () => [] },   // Y 轴类目（如城市名）
  data: { type: Array, default: () => [] },         // 数值数组
  title: { type: String, default: '' },
  height: { type: String, default: '400px' },
  loading: { type: Boolean, default: false },
  formatter: { type: Function, default: (v) => v }  // 标签格式化函数
})

const colors = getChartColors()

const chartOption = computed(() => {
  if (!props.categories.length) return {}
  // 倒序让 Top1 显示在最上面
  const cats = [...props.categories].reverse()
  const vals = [...props.data].reverse()
  return {
    title: props.title ? {
      text: props.title,
      left: 'center',
      textStyle: { fontSize: 14 }
    } : undefined,
    tooltip: { trigger: 'axis' },
    grid: { left: '3%', right: '8%', bottom: '3%', top: '10%', containLabel: true },
    xAxis: { type: 'value' },
    yAxis: {
      type: 'category',
      data: cats,
      axisLabel: { fontSize: 12 }
    },
    series: [{
      type: 'bar',
      data: vals,
      itemStyle: {
        borderRadius: [0, 4, 4, 0],
        color: (params) => colors[params.dataIndex % colors.length]
      },
      label: {
        show: true,
        position: 'right',
        formatter: (p) => props.formatter(p.value),
        fontSize: 11
      }
    }]
  }
})
</script>

<style scoped>
.horizontal-bar-wrapper { width: 100%; }
</style>
