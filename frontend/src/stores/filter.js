// 跨页面共享的筛选条件 store
// 用途：首页、可视化、公司画像、AI 助手等多页面共享筛选条件
//       切换页面时条件不丢失，无需重复选择
import { defineStore } from 'pinia'

export const useFilterStore = defineStore('filter', {
  state: () => ({
    // 城市筛选（可多选，空数组表示全部）
    cities: [],
    // 学历筛选（可多选）
    educations: [],
    // 经验要求筛选（可多选）
    experiences: [],
    // 行业筛选（可多选）
    industries: [],
    // 薪资范围（单位：K/月）
    salaryRange: {
      min: 0,
      max: 100
    },
    // 关键词搜索
    keyword: '',
    // 可选值列表（从后端 /data/filters 获取，用于下拉框选项）
    filterOptions: {
      cities: [],
      educations: [],
      experiences: [],
      industries: []
    }
  }),

  getters: {
    // 判断是否有激活的筛选条件
    hasActiveFilter(state) {
      return (
        state.cities.length > 0 ||
        state.educations.length > 0 ||
        state.experiences.length > 0 ||
        state.industries.length > 0 ||
        state.salaryRange.min > 0 ||
        state.salaryRange.max < 100 ||
        state.keyword.trim() !== ''
      )
    },

    // 生成传给后端的查询参数
    queryParams(state) {
      const params = {}
      if (state.cities.length) params.city = state.cities.join(',')
      if (state.educations.length) params.education = state.educations.join(',')
      if (state.experiences.length) params.experience = state.experiences.join(',')
      if (state.industries.length) params.industry = state.industries.join(',')
      if (state.salaryRange.min > 0) params.salary_min = state.salaryRange.min
      if (state.salaryRange.max < 100) params.salary_max = state.salaryRange.max
      if (state.keyword.trim()) params.keyword = state.keyword.trim()
      return params
    },

    // 激活条件数量（用于角标展示）
    activeCount(state) {
      let n = 0
      if (state.cities.length) n++
      if (state.educations.length) n++
      if (state.experiences.length) n++
      if (state.industries.length) n++
      if (state.salaryRange.min > 0 || state.salaryRange.max < 100) n++
      if (state.keyword.trim()) n++
      return n
    }
  },

  actions: {
    // 初始化可选值列表
    setFilterOptions(options) {
      this.filterOptions = { ...this.filterOptions, ...options }
    },

    // 批量设置筛选条件
    setFilters(filters) {
      Object.keys(filters).forEach(key => {
        if (key in this) this[key] = filters[key]
      })
    },

    // 重置全部筛选条件
    resetFilters() {
      this.cities = []
      this.educations = []
      this.experiences = []
      this.industries = []
      this.salaryRange = { min: 0, max: 100 }
      this.keyword = ''
    },

    // 只重置某个维度
    resetField(field) {
      if (field === 'salaryRange') {
        this.salaryRange = { min: 0, max: 100 }
      } else if (field in this) {
        this[field] = Array.isArray(this[field]) ? [] : ''
      }
    }
  }
})
