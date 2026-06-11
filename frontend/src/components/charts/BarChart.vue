<!--
  通用垂直柱状图组件（可复用）
  用法示例：
  <BarChart :data="[10, 20, 30]" :categories="['A', 'B', 'C']" title="岗位数量" />

  Props:
    - categories: X 轴类目数组
    - data: 数值数组
    - title: 图表标题（可选）
    - color: 柱体颜色（可选）
    - rotate: X 轴标签旋转角度（可选，默认 0）
    - height: 图表高度（可选，默认 '400px'）
    - loading: 是否显示加载态（可选）
-->
<template>
  <div class="bar-chart-wrapper">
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
  data: { type: Array, default: () => [] },
  title: { type: String, default: '' },
  color: { type: String, default: '' },
  rotate: { type: Number, default: 0 },
  height: { type: String, default: '400px' },
  loading: { type: Boolean, default: false }
})

const colors = getChartColors()

const chartOption = computed(() => {
  if (!props.categories.length) return {}
  return {
    title: props.title ? {
      text: props.title,
      left: 'center',
      textStyle: { fontSize: 14 }
    } : undefined,
    tooltip: { trigger: 'axis' },
    grid: { left: '3%', right: '4%', bottom: '12%', top: '10%', containLabel: true },
    xAxis: {
      type: 'category',
      data: props.categories,
      axisLabel: { rotate: props.rotate, fontSize: 11 }
    },
    yAxis: { type: 'value' },
    dataZoom: [{ type: 'inside' }],
    series: [{
      type: 'bar',
      data: props.data,
      barWidth: '60%',
      itemStyle: {
        color: props.color || colors[0],
        borderRadius: [4, 4, 0, 0]
      }
    }]
  }
})
</script>

<style scoped>
.bar-chart-wrapper {
  width: 100%;
}
</style>
