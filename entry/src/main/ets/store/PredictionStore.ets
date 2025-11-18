import { PredictionItem } from '../model/Workout'

export class PredictionStore {
  private static instance: PredictionStore
  static getInstance(): PredictionStore {
    if (!PredictionStore.instance) {
      PredictionStore.instance = new PredictionStore()
    }
    return PredictionStore.instance
  }

  predictions: PredictionItem[] = []
  lastUpdated: number = 0

  loadMock(): void {
    this.predictions = [
      { title: '本周动作正确率', description: '预测保持在 82% 以上，继续关注核心稳定。', confidence: 0.78 },
      { title: '步数达标概率', description: '未来7天有 65% 概率完成 80% 以上步数目标。', confidence: 0.65 },
      { title: '训练风险提示', description: '若连续高强度训练超过3天，疲劳指数将升高。', confidence: 0.52 }
    ]
    this.lastUpdated = Date.now()
  }
}
