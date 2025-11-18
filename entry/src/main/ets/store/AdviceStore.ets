import { HealthAdviceItem, RecoveryAdviceItem } from '../model/Workout'

export class AdviceStore {
  private static instance: AdviceStore
  static getInstance(): AdviceStore { return this.instance ?? (this.instance = new AdviceStore()) }

  recoveryAdvices: RecoveryAdviceItem[] = [
    { title: '训练负荷', content: '今日训练负荷在可控范围，建议继续保持拉伸。', suggestedAction: '10分钟放松跑 + 拉伸' },
    { title: '疲劳指数', content: '检测到步频波动增大，注意补充睡眠与碳水。', suggestedAction: '保证8小时睡眠，补充碳水化合物' }
  ]

  healthTips: HealthAdviceItem[] = [
    { title: '上肢放松', tips: ['肩部保持放松', '双臂前后摆动不过跨'] },
    { title: '核心控制', tips: ['保持骨盆稳定', '注意躯干轻微前倾'] }
  ]
  lastUpdated: number = Date.now()

  refreshMockData() {
    this.recoveryAdvices = [...this.recoveryAdvices].sort(() => Math.random() - 0.5)
    this.healthTips = [...this.healthTips].sort(() => Math.random() - 0.5)
    this.lastUpdated = Date.now()
  }
}
