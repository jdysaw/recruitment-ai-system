// ECharts 通用注册器（供所有可复用图表组件共用，避免重复注册）
import { use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { BarChart, LineChart, PieChart, ScatterChart, BoxplotChart } from 'echarts/charts'
import {
  TitleComponent, TooltipComponent, GridComponent, LegendComponent,
  DataZoomComponent, MarkLineComponent, ToolboxComponent
} from 'echarts/components'

let registered = false
export function registerECharts() {
  if (registered) return
  use([
    CanvasRenderer,
    BarChart, LineChart, PieChart, ScatterChart, BoxplotChart,
    TitleComponent, TooltipComponent, GridComponent, LegendComponent,
    DataZoomComponent, MarkLineComponent, ToolboxComponent
  ])
  registered = true
}
