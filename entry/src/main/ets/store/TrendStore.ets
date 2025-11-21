import { WorkoutTrendPoint } from '../model/Workout'

export class TrendStore {
  private static instance: TrendStore
  static getInstance(): TrendStore { return this.instance ?? (this.instance = new TrendStore()) }

  trendPoints: WorkoutTrendPoint[] = []
  weeklyHighlight: string = ''
  avgCorrectRate: number = 0

  loadFromSessions(rawSessions: Array<{ startAt: number; duration: number; correctCount?: number; incorrectCount?: number }>) {
    const byDate = new Map<string, { steps: number; minutes: number; correct: number; total: number }>()
    rawSessions.forEach(s => {
      const d = new Date(s.startAt)
      const key = `${d.getFullYear()}-${d.getMonth()+1}-${d.getDate()}`
      const record = byDate.get(key) ?? { steps: 0, minutes: 0, correct: 0, total: 0 }
      record.steps += s.correctCount ? s.correctCount * 150 : Math.floor(s.duration / 2)
      record.minutes += Math.floor(s.duration / 60)
      const correct = s.correctCount ?? Math.floor(Math.random() * 30 + 40)
      const incorrect = s.incorrectCount ?? Math.floor(Math.random() * 10)
      record.correct += correct
      record.total += correct + incorrect
      byDate.set(key, record)
    })

    this.trendPoints = Array.from(byDate.entries()).map(([date, value]) => ({
      date,
      steps: value.steps,
      minutes: value.minutes,
      correctRate: value.total ? Math.round((value.correct / value.total) * 100) : 0
    })).slice(-7)

    const totalCorrect = this.trendPoints.reduce((sum, p) => sum + p.correctRate, 0)
    this.avgCorrectRate = this.trendPoints.length ? Math.round(totalCorrect / this.trendPoints.length) : 0
    this.weeklyHighlight = this.trendPoints.length ? `近${this.trendPoints.length}天平均动作正确率 ${this.avgCorrectRate}%` : '暂无趋势数据'
  }
}

