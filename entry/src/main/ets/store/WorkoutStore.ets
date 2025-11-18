import { WorkoutSummary } from '../model/Workout'

export interface WorkoutSession {
  id: number
  type: string
  startAt: number
  endAt?: number
  duration: number // seconds
  steps?: number
  distance?: number
  avgHeartRate?: number
  correctCount?: number
  incorrectCount?: number
  suggestions: string[]
}

export interface LiveMetrics {
  pace: string
  cadence: number
  heartRate: number
}

export class WorkoutStore {
  private static instance: WorkoutStore
  static getInstance(): WorkoutStore {
    if (!WorkoutStore.instance) {
      WorkoutStore.instance = new WorkoutStore()
    }
    return WorkoutStore.instance
  }

  sessions: WorkoutSession[] = []
  recentSessions: WorkoutSession[] = []
  todaySteps: number = 0
  todayDuration: number = 0 // minutes
  goalProgress: number = 0
  todayCorrect: number = 0
  todayIncorrect: number = 0
  correctRate: number = 0
  restingHeartRate: number = 58
  avgHeartRate: number = 0
  trainingLoad: number = 0
  reminderText: string = ''
  latestInsight: string = ''

  // live
  liveMetrics: LiveMetrics = { pace: '0:00', cadence: 0, heartRate: 0 }
  suggestions: string[] = []
  private current?: WorkoutSession

  loadFromStorage(): void {
    try {
      const raw = AppStorage.Get('workout_sessions') as string
      if (raw) {
        this.sessions = JSON.parse(raw) as WorkoutSession[]
      }
    } catch {}
    this.computeStats()
  }

  refreshStats(): void {
    this.computeStats()
  }

  private save(): void {
    AppStorage.SetOrCreate('workout_sessions', JSON.stringify(this.sessions))
  }

  beginSession(type: string): void {
    const s: WorkoutSession = { id: Date.now(), type, startAt: Date.now(), duration: 0, suggestions: [] }
    this.current = s
    this.suggestions = []
  }

  updateLiveMetrics(m: Partial<LiveMetrics>): void {
    this.liveMetrics = {
      pace: m.pace ?? this.liveMetrics.pace,
      cadence: m.cadence ?? this.liveMetrics.cadence,
      heartRate: m.heartRate ?? this.liveMetrics.heartRate
    }
  }

  pushSuggestion(s: string): void {
    this.suggestions.unshift(s)
    if (this.suggestions.length > 20) {
      this.suggestions.pop()
    }
  }

  endSession(): void {
    if (!this.current) {
      return
    }
    const end = Date.now()
    const durationSec = Math.max(1, Math.floor((end - this.current.startAt)/1000))
    const finished: WorkoutSession = {
      id: this.current.id,
      type: this.current.type,
      startAt: this.current.startAt,
      endAt: end,
      duration: durationSec,
      avgHeartRate: this.liveMetrics.heartRate,
      suggestions: this.suggestions.slice(),
      correctCount: Math.floor(Math.random()*20+10),
      incorrectCount: Math.floor(Math.random()*10)
    }
    this.sessions.unshift(finished)
    this.current = undefined
    this.save()
    this.computeStats()
  }

  getSummary(): WorkoutSummary {
    return {
      todaySteps: this.todaySteps,
      todayMinutes: this.todayDuration,
      todayCorrect: this.todayCorrect,
      todayIncorrect: this.todayIncorrect,
      correctRate: this.correctRate,
      restingHeartRate: this.restingHeartRate,
      avgHeartRate: this.avgHeartRate,
      trainingLoad: this.trainingLoad,
      reminderText: this.reminderText,
      latestInsight: this.latestInsight
    }
  }

  private computeStats(): void {
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    let steps = 0
    let mins = 0
    let correct = 0
    let incorrect = 0
    let hr = 0
    let hrSamples = 0
    this.recentSessions = this.sessions.slice(0, 5)
    for (const s of this.sessions) {
      if (s.startAt >= today.getTime()) {
        steps += s.steps ?? Math.floor(s.duration/2)
        mins += Math.floor(s.duration/60)
        correct += s.correctCount ?? Math.floor(s.duration/60 * 8)
        incorrect += s.incorrectCount ?? Math.floor(s.duration/60 * 2)
        if (s.avgHeartRate) {
          hr += s.avgHeartRate
          hrSamples++
        }
      }
    }
    this.todaySteps = steps
    this.todayDuration = mins
    const stepTarget = (AppStorage.Get('goal_steps') as number) || 10000
    const minuteTarget = (AppStorage.Get('goal_minutes') as number) || 30
    const stepRate = Math.min(1, steps/stepTarget)
    const minRate = Math.min(1, mins/minuteTarget)
    this.goalProgress = Math.round(Math.min(1, (stepRate + minRate)/2) * 100) / 100
    this.todayCorrect = correct
    this.todayIncorrect = incorrect
    this.correctRate = (correct + incorrect) === 0 ? 0 : Math.round(correct / (correct + incorrect) * 100)
    this.avgHeartRate = hrSamples === 0 ? 0 : Math.round(hr / hrSamples)
    this.trainingLoad = Math.min(500, Math.round((mins * 6) + (this.avgHeartRate - 50)))
    this.reminderText = mins < minuteTarget ? `今天还差 ${minuteTarget - mins} 分钟运动` : '今日目标已完成，坚持不错'
    this.latestInsight = this.correctRate > 80 ? '动作稳定，可尝试提升节奏' : '动作略不稳定，注意核心收紧'
  }
}
