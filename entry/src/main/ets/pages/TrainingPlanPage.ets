import { PlanStore } from '../store/PlanStore'
import { TrainingPlanItem } from '../model/Workout'

@Entry
@Component
export struct TrainingPlanPage {
  private store: PlanStore = PlanStore.getInstance()

  aboutToAppear() {
    this.store.load()
  }

  build() {
    Scroll() {
      Column() {
        Text('训练计划与指导')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16, top: 16 })

        ForEach(this.store.plans, (plan: TrainingPlanItem, index: number) => {
          Column() {
            Row() {
              Column() {
                Text(plan.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Text(plan.goal)
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ top: 4 })
              }
              Row() {
                Text(plan.completed ? '已完成' : '待执行')
                  .fontSize(12)
                  .fontColor(plan.completed ? '#4CAF50' : '#FF6B35')
                  .margin({ right: 8 })
                Checkbox()
                  .select(plan.completed)
                  .onChange((isChecked: boolean) => {
                    if (isChecked !== plan.completed) {
                      this.store.toggleComplete(plan.id)
                    }
                  })
              }
            }
            Text(`强度：${plan.intensity} · ${plan.durationMinutes}分钟 · ${plan.scheduledDay}`)
              .fontSize(12)
              .fontColor('#888888')
              .margin({ top: 8 })
            Text(`训练要点：${plan.focus}`)
              .fontSize(12)
              .fontColor('#888888')
              .margin({ top: 4 })
            Button('查看指导')
              .width('100%')
              .height(36)
              .margin({ top: 10 })
              .backgroundColor('#FF6B35')
              .fontColor(Color.White)
              .onClick(() => AlertDialog.show({ title: plan.title, message: '图文/视频指导上线中，敬请期待' }))
          }
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 })
        }, (plan: TrainingPlanItem, index: number) => plan.id)
      }
    }
    .scrollBar(BarState.Off)
    .backgroundColor('#F5F5F5')
    .width('100%')
    .height('100%')
  }
}
