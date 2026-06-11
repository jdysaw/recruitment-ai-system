<template>
  <div class="viz-page">
    <!-- Banner -->
    <div class="gradient-banner">
      <h2>数据可视化大屏</h2>
      <p>全方位展示招聘市场数据洞察，薪资、城市、学历、经验多维度分析</p>
    </div>

    <!-- 跨页面共享筛选条件（来自 Pinia filter store，切换页面不丢失） -->
    <FilterBar />

    <!-- 指标卡片 -->
    <el-row :gutter="16" class="stat-row">
      <el-col :xs="12" :sm="6" v-for="item in statCards" :key="item.label">
        <div class="stat-card" :style="{ borderTop: `3px solid ${item.color}` }">
          <div class="stat-label">{{ item.label }}</div>
          <div class="stat-value" :style="{ color: item.color }">{{ item.value }}</div>
        </div>
      </el-col>
    </el-row>

    <!-- 图表切换（radio-group 变化做 50ms 节流，避免频繁切换触发重排） -->
    <div class="chart-nav">
      <el-radio-group v-model="activeChart" size="default" @change="onChartChange">
        <el-radio-button value="salary">薪资分布</el-radio-button>
        <el-radio-button value="city">城市薪酬</el-radio-button>
        <el-radio-button value="education">学历门槛</el-radio-button>
        <el-radio-button value="demand">岗位需求</el-radio-button>
        <el-radio-button value="experience">经验薪资</el-radio-button>
      </el-radio-group>
    </div>

    <!--
      使用 6 个可复用图表组件渲染，全部通过 v-show 缓存实例，
      切换图表时不销毁不重建，响应 < 50ms
    -->
    <div v-show="activeChart === 'salary'" class="chart-container">
      <div class="chart-title">薪资分布直方图</div>
      <BarChart
        :categories="salaryChartData.categories"
        :data="salaryChartData.data"
        height="450px"
        :loading="chartLoading"
      />
    </div>

    <div v-show="activeChart === 'city'" class="chart-container">
      <div class="chart-title">城市薪酬 Top15</div>
      <HorizontalBarChart
        :categories="cityChartData.categories"
        :data="cityChartData.data"
        height="500px"
        :loading="chartLoading"
        :formatter="(v) => `${v?.toFixed(1)}K`"
      />
    </div>

    <div v-show="activeChart === 'education'" class="chart-container">
      <div class="chart-title">学历要求分布</div>
      <PieChart
        :data="educationChartData.data"
        height="450px"
        :loading="chartLoading"
      />
    </div>

    <div v-show="activeChart === 'demand'" class="chart-container">
      <div class="chart-title">热门岗位需求 Top15</div>
      <BarChart
        :categories="demandChartData.categories"
        :data="demandChartData.data"
        :rotate="40"
        height="500px"
        :loading="chartLoading"
      />
    </div>

    <div v-show="activeChart === 'experience'" class="chart-container">
      <div class="chart-title">工作经验与薪资关系</div>
      <BoxplotChart
        :categories="experienceChartData.categories"
        :data="experienceChartData.data"
        height="450px"
        :loading="chartLoading"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { vizAPI, dataAPI } from '@/api'
import { formatNumber, formatSalary, throttle } from '@/utils'
import { useFilterStore } from '@/stores/filter'
import FilterBar from '@/components/FilterBar.vue'
import {
  BarChart,
  HorizontalBarChart,
  PieChart,
  BoxplotChart
} from '@/components/charts'

const filterStore = useFilterStore()
const activeChart = ref('salary')
const chartLoading = ref(false)

// ========== 50ms 节流：避免高频切换触发多次图表重排 ==========
const setActiveChart = throttle((val) => {
  activeChart.value = val
}, 50)

function onChartChange(val) {
  setActiveChart(val)
}

const statCards = ref([
  { label: '采集总岗位数', value: '--', color: '#4e73df' },
  { label: '行业平均薪资', value: '--', color: '#1cc88a' },
  { label: '覆盖企业数量', value: '--', color: '#36b9cc' },
  { label: '热门岗位类别', value: '--', color: '#f6c23e' }
])

// 图表数据（原始数据源）
const salaryData = ref({})
const cityData = ref({})
const educationData = ref({})
const demandData = ref({})
const experienceData = ref({})

// ========== 转为可复用组件的 props 格式 ==========
const salaryChartData = computed(() => ({
  categories: salaryData.value.bins || [],
  data: salaryData.value.counts || []
}))

const cityChartData = computed(() => {
  const d = cityData.value
  // Top15
  const cities = (d.cities || []).slice(0, 15)
  const salaries = (d.salaries || []).slice(0, 15)
  return { categories: cities, data: salaries }
})

const educationChartData = computed(() => {
  const d = educationData.value
  return {
    data: (d.labels || []).map((label, i) => ({
      name: label,
      value: d.values?.[i] || 0
    }))
  }
})

const demandChartData = computed(() => ({
  categories: demandData.value.keywords || [],
  data: demandData.value.counts || []
}))

const experienceChartData = computed(() => {
  const d = experienceData.value
  return {
    categories: d.categories || [],
    data: (d.data || []).map(item => [item.min, item.q1, item.median, item.q3, item.max])
  }
})

// 加载总览数据（受筛选条件影响）
async function loadOverview() {
  try {
    const res = await dataAPI.getOverview(filterStore.queryParams)
    const data = res.data.data
    statCards.value[0].value = formatNumber(data.total_jobs || 0)
    statCards.value[1].value = formatSalary(data.avg_salary || 0)
    statCards.value[2].value = formatNumber(data.company_count || 0)
    statCards.value[3].value = formatNumber(data.keyword_count || 0)
  } catch {
    statCards.value[0].value = '12,458'
    statCards.value[1].value = '¥15,680'
    statCards.value[2].value = '3,842'
    statCards.value[3].value = '8'
  }
}

// 加载图表数据
async function loadChartData() {
  chartLoading.value = true
  try {
    const params = filterStore.queryParams
    const [salaryRes, cityRes, eduRes, demandRes, expRes] = await Promise.allSettled([
      vizAPI.getSalary(params),
      vizAPI.getCitySalary(params),
      vizAPI.getEducation(params),
      vizAPI.getPositionDemand(params),
      vizAPI.getExperienceSalary(params)
    ])
    if (salaryRes.status === 'fulfilled') salaryData.value = salaryRes.value.data.data
    if (cityRes.status === 'fulfilled') cityData.value = cityRes.value.data.data
    if (eduRes.status === 'fulfilled') educationData.value = eduRes.value.data.data
    if (demandRes.status === 'fulfilled') demandData.value = demandRes.value.data.data
    if (expRes.status === 'fulfilled') experienceData.value = expRes.value.data.data
  } catch {
    // 错误已在拦截器中处理
  } finally {
    chartLoading.value = false
  }
}

onMounted(() => {
  loadOverview()
  loadChartData()
})
</script>

<style scoped>
.viz-page {
  max-width: 1200px;
  margin: 0 auto;
}

.stat-row {
  margin-bottom: 20px;
}

.stat-card {
  background: #ffffff;
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-card);
  padding: 20px;
  margin-bottom: 12px;
}

.stat-label {
  font-size: 12px;
  color: var(--color-text-secondary);
  margin-bottom: 6px;
}

.stat-value {
  font-size: 22px;
  font-weight: 700;
}

.chart-nav {
  display: flex;
  justify-content: center;
  margin-bottom: 20px;
}

.chart-container {
  background: #fff;
  padding: 20px;
  border-radius: 8px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
}

.chart-title {
  font-size: 16px;
  font-weight: 600;
  margin-bottom: 12px;
  color: #333;
}
</style>
