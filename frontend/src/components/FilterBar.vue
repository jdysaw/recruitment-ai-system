<!--
  跨页面共享筛选条件组件（可复用）
  使用 Pinia useFilterStore 共享状态，可放在 Home / Visualization / CompanyProfile 等页面
-->
<template>
  <div class="filter-bar" v-if="filterStore.hasActiveFilter || showAlways">
    <el-form :inline="true" size="small" class="filter-form">
      <!-- 城市 -->
      <el-form-item v-if="filterStore.filterOptions.cities.length" label="城市">
        <el-select
          v-model="filterStore.cities"
          multiple
          collapse-tags
          collapse-tags-tooltip
          placeholder="全部城市"
          style="width: 200px"
        >
          <el-option
            v-for="c in filterStore.filterOptions.cities"
            :key="c"
            :label="c"
            :value="c"
          />
        </el-select>
      </el-form-item>

      <!-- 学历 -->
      <el-form-item v-if="filterStore.filterOptions.educations.length" label="学历">
        <el-select
          v-model="filterStore.educations"
          multiple
          collapse-tags
          placeholder="全部学历"
          style="width: 180px"
        >
          <el-option
            v-for="e in filterStore.filterOptions.educations"
            :key="e"
            :label="e"
            :value="e"
          />
        </el-select>
      </el-form-item>

      <!-- 经验 -->
      <el-form-item v-if="filterStore.filterOptions.experiences.length" label="经验">
        <el-select
          v-model="filterStore.experiences"
          multiple
          collapse-tags
          placeholder="全部经验"
          style="width: 180px"
        >
          <el-option
            v-for="x in filterStore.filterOptions.experiences"
            :key="x"
            :label="x"
            :value="x"
          />
        </el-select>
      </el-form-item>

      <!-- 薪资范围 -->
      <el-form-item label="薪资 (K)">
        <el-slider
          v-model="salaryModel"
          range
          :min="0"
          :max="100"
          :step="1"
          style="width: 180px"
          @change="onSalaryChange"
        />
      </el-form-item>

      <!-- 关键词 -->
      <el-form-item label="关键词">
        <el-input
          v-model="filterStore.keyword"
          placeholder="搜索岗位/公司"
          clearable
          style="width: 180px"
        />
      </el-form-item>

      <!-- 重置 -->
      <el-form-item>
        <el-button type="primary" plain size="small" @click="filterStore.resetFilters()">
          重置 ({{ filterStore.activeCount }})
        </el-button>
      </el-form-item>
    </el-form>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useFilterStore } from '@/stores/filter'

defineProps({
  showAlways: { type: Boolean, default: false }
})

const filterStore = useFilterStore()

// 薪资范围：slider 需要数组形式
const salaryModel = computed({
  get: () => [filterStore.salaryRange.min, filterStore.salaryRange.max],
  set: (val) => {
    filterStore.salaryRange.min = val[0]
    filterStore.salaryRange.max = val[1]
  }
})

function onSalaryChange(val) {
  filterStore.salaryRange.min = val[0]
  filterStore.salaryRange.max = val[1]
}
</script>

<style scoped>
.filter-bar {
  background: #fff;
  padding: 12px 16px;
  border-radius: 8px;
  margin-bottom: 16px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
}
.filter-form .el-form-item {
  margin-bottom: 0;
  margin-right: 12px;
}
</style>
