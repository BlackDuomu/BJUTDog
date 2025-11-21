interface StoredSession {
  startAt: number
  duration: number
  steps?: number
}

export class GoalStore {
  private static instance: GoalStore
  static getInstance(): GoalStore {
    if (!GoalStore.instance) {
      GoalStore.instance = new GoalStore()
    }
    return GoalStore.instance
  }

  dailyStepTarget: number = 10000
  dailyMinutesTarget: number = 30
  goalProgress: number = 0
  progressText: string = ''

  loadFromStorage(): void {
    this.dailyStepTarget = (AppStorage.Get('goal_steps') as number) || 10000
    this.dailyMinutesTarget = (AppStorage.Get('goal_minutes') as number) || 30
    this.computeProgress()
  }

  updateTargets(steps: number, minutes: number): void {
    this.dailyStepTarget = steps
    this.dailyMinutesTarget = minutes
    AppStorage.SetOrCreate('goal_steps', steps)
    AppStorage.SetOrCreate('goal_minutes', minutes)
    this.computeProgress()
  }

  computeProgress(): void {
    const steps = (AppStorage.Get('workout_today_steps') as number) || 0
    const mins = (AppStorage.Get('workout_today_minutes') as number) || 0
    
    const stepRate = Math.min(1, steps/this.dailyStepTarget)
    const minRate = Math.min(1, mins/this.dailyMinutesTarget)
    this.goalProgress = Math.round(Math.min(1, (stepRate + minRate)/2) * 100)/100
    this.progressText = `今日 ${steps}步 / ${this.dailyStepTarget}步，${mins}分钟 / ${this.dailyMinutesTarget}分钟`
  }
}
