<!--
  通用词云图组件（可复用）
  用于技能词云、关键词词云等场景

  注：ECharts 本身不支持词云，使用 echarts-wordcloud 插件；
      若未安装插件则降级为「按权重排序的横向柱状图」展示
-->
<template>
  <div class="wordcloud-chart-wrapper">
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
import { use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { BarChart } from 'echarts/charts'
import {
  TitleComponent, TooltipComponent, GridComponent
} from 'echarts/components'
import { getChartColors } from '@/utils'

use([CanvasRenderer, BarChart, TitleComponent, TooltipComponent, GridComponent])

// 尝试加载 echarts-wordcloud 插件
let hasWordCloud = false
try {
  // eslint-disable-next-line no-undef
  const wc = await import('echarts-wordcloud')
  use([wc.default || wc])
  hasWordCloud = true
} catch {
  hasWordCloud = false
}

const props = defineProps({
  data: { type: Array, default: () => [] },    // [{name, value}]
  title: { type: String, default: '' },
  height: { type: String, default: '400px' },
  loading: { type: Boolean, default: false }
})

const colors = getChartColors()

const chartOption = computed(() => {
  if (!props.data.length) return {}

  // 如果安装了 echarts-wordcloud，用词云渲染
  if (hasWordCloud) {
    return {
      title: props.title ? {
        text: props.title,
        left: 'center',
        textStyle: { fontSize: 14 }
      } : undefined,
      tooltip: { show: true },
      series: [{
        type: 'wordCloud',
        shape: 'circle',
        left: 'center',
        top: 'center',
        width: '90%',
        height: '90%',
        sizeRange: [14, 60],
        rotationRange: [-45, 45],
        textStyle: {
          fontFamily: 'sans-serif',
          color: () => colors[Math.floor(Math.random() * colors.length)]
        },
        data: props.data
      }]
    }
  }

  // 降级：取 Top 20 用横向柱状图展示
  const top20 = [...props.data].sort((a, b) => b.value - a.value).slice(0, 20)
  const names = top20.map(d => d.name).reverse()
  const values = top20.map(d => d.value).reverse()
  return {
    title: props.title ? {
      text: props.title + '（Top 20）',
      left: 'center',
      textStyle: { fontSize: 14 }
    } : undefined,
    tooltip: { trigger: 'axis' },
    grid: { left: '3%', right: '10%', bottom: '3%', top: '12%', containLabel: true },
    xAxis: { type: 'value' },
    yAxis: {
      type: 'category',
      data: names,
      axisLabel: { fontSize: 11 }
    },
    series: [{
      type: 'bar',
      data: values,
      itemStyle: {
        borderRadius: [0, 4, 4, 0],
        color: (params) => colors[params.dataIndex % colors.length]
      },
      label: { show: true, position: 'right', fontSize: 11 }
    }]
  }
})
</script>

<style scoped>
.wordcloud-chart-wrapper { width: 100%; }
</style>
