// Using global timers avoids depending on @ohos.timer which is unavailable in this build environment.

export interface MetricUpdate { pace?: string; cadence?: number; heartRate?: number }

type MetricCb = (metrics: MetricUpdate) => void

type SuggestCb = (suggestion: string) => void

const suggestionsPool: string[] = [
  '摆臂幅度略小，建议加大前后摆幅',
  '落地过跟，尝试前脚掌过渡',
  '躯干前倾角度偏大，保持微微前倾即可',
  '步频偏低，提升到170-180更省力',
  '肩颈放松，避免聳肩',
  '呼吸节律不稳，试试2吸2呼',
  '膝盖内扣迹象，注意对齐',
  '步幅略大，缩短步幅提高步频'
]

class Engine {
  private intervalId?: number
  private suggestionIntervalId?: number
  private hr: number = 120
  private cadence: number = 160
  private paceSec: number = 360

  start(metricCb: MetricCb, suggestCb: SuggestCb): void {
    this.stop()
    this.hr = 120
    this.cadence = 160
    this.paceSec = 360
    
    const updateMetrics = () => {
      this.hr = Math.max(90, Math.min(185, this.hr + Math.floor(Math.random()*11-5)))
      this.cadence = Math.max(140, Math.min(190, this.cadence + Math.floor(Math.random()*9-4)))
      this.paceSec = Math.max(240, Math.min(480, this.paceSec + Math.floor(Math.random()*13-6)))
      
      const minutes = Math.floor(this.paceSec/60)
      const seconds = this.paceSec%60
      const pace = `${minutes}:${seconds.toString().padStart(2,'0')}`
      
      metricCb({ heartRate: this.hr, cadence: this.cadence, pace })
    }
    
    const updateSuggestion = () => {
      const tip = suggestionsPool[Math.floor(Math.random() * suggestionsPool.length)]
      suggestCb(tip)
    }
    
    updateMetrics()
    this.intervalId = setInterval(updateMetrics, 800)
    this.suggestionIntervalId = setInterval(updateSuggestion, 8000)
  }

  stop(): void {
    if (this.intervalId !== undefined) {
      clearInterval(this.intervalId)
      this.intervalId = undefined
    }
    if (this.suggestionIntervalId !== undefined) {
      clearInterval(this.suggestionIntervalId)
      this.suggestionIntervalId = undefined
    }
  }
}

export const PostureEngineMock = new Engine()
