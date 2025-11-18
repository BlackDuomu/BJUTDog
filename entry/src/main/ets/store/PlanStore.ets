import { TrainingPlanItem } from '../model/Workout'

const defaultPlans: TrainingPlanItem[] = [
  {
    id: 'plan-run-tech',
    title: '跑姿技术巩固',
    goal: '提升节奏与落地稳定性',
    intensity: '中等',
    durationMinutes: 30,
    focus: '跑步',
    scheduledDay: '周一',
    completed: false
  },
  {
    id: 'plan-core',
    title: '核心激活训练',
    goal: '增强核心稳定，减少摇摆',
    intensity: '高强度',
    durationMinutes: 20,
    focus: '核心力量',
    scheduledDay: '周三',
    completed: false
  },
  {
    id: 'plan-recovery',
    title: '放松慢跑 + 拉伸',
    goal: '缓解疲劳，维持心率区间',
    intensity: '轻松',
    durationMinutes: 25,
    focus: '恢复',
    scheduledDay: '周五',
    completed: false
  }
]

export class PlanStore {
  private static instance: PlanStore
  static getInstance(): PlanStore {
    if (!PlanStore.instance) {
      PlanStore.instance = new PlanStore()
    }
    return PlanStore.instance
  }

  plans: TrainingPlanItem[] = []

  load(): void {
    const saved = AppStorage.Get('training_plans') as string
    if (saved) {
      try {
        this.plans = JSON.parse(saved) as TrainingPlanItem[]
        return
      } catch {}
    }
    this.plans = defaultPlans
    this.persist()
  }

  toggleComplete(id: string): void {
    this.plans = this.plans.map((plan: TrainingPlanItem): TrainingPlanItem => {
      if (plan.id !== id) {
        return plan
      }
      const updated: TrainingPlanItem = {
        id: plan.id,
        title: plan.title,
        goal: plan.goal,
        intensity: plan.intensity,
        durationMinutes: plan.durationMinutes,
        focus: plan.focus,
        scheduledDay: plan.scheduledDay,
        completed: !plan.completed
      }
      return updated
    })
    this.persist()
  }

  getUpcoming(): TrainingPlanItem | undefined {
    return this.plans.find((plan: TrainingPlanItem) => !plan.completed)
  }

  private persist(): void {
    AppStorage.SetOrCreate('training_plans', JSON.stringify(this.plans))
  }
}
