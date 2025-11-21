export interface WorkoutSummary {
  todaySteps: number
  todayMinutes: number
  todayCorrect: number
  todayIncorrect: number
  correctRate: number
  restingHeartRate: number
  avgHeartRate: number
  trainingLoad: number
  reminderText: string
  latestInsight: string
}

export interface WorkoutTrendPoint {
  date: string
  steps: number
  minutes: number
  correctRate: number
}

export interface TrainingPlanItem {
  id: string
  title: string
  goal: string
  intensity: '轻松' | '中等' | '高强度'
  durationMinutes: number
  focus: string
  scheduledDay: string
  completed: boolean
}

export interface RecoveryAdviceItem {
  title: string
  content: string
  suggestedAction: string
}

export interface PredictionItem {
  title: string
  description: string
  confidence: number
}

export interface HealthAdviceItem {
  title: string
  tips: string[]
}
