import { GoalStore } from '../store/GoalStore'

@Entry
@Component
export struct GoalsPage {
  private store: GoalStore = GoalStore.getInstance()
  @State targetSteps: number = 10000
  @State targetMinutes: number = 30

  aboutToAppear() {
    this.store.loadFromStorage()
    this.targetSteps = this.store.dailyStepTarget
    this.targetMinutes = this.store.dailyMinutesTarget
  }

  build() {
    Column() {
      Text('运动目标设置').fontSize(20).fontWeight(FontWeight.Bold).margin({ left: 16, top: 16 })

      Column() {
        Text('每日步数目标').fontSize(14)
        Slider({ value: this.targetSteps, min: 1000, max: 30000, step: 500 })
          .onChange((v:number)=> this.targetSteps = Math.floor(v))
        Text(`${this.targetSteps} 步`).fontSize(14).fontColor('#666666')
      }
      .backgroundColor(Color.White).borderRadius(12).padding(16)
      .margin({ left: 16, right: 16, top: 12 })

      Column() {
        Text('每日运动时长目标').fontSize(14)
        Slider({ value: this.targetMinutes, min: 10, max: 180, step: 5 })
          .onChange((v:number)=> this.targetMinutes = Math.floor(v))
        Text(`${this.targetMinutes} 分钟`).fontSize(14).fontColor('#666666')
      }
      .backgroundColor(Color.White).borderRadius(12).padding(16)
      .margin({ left: 16, right: 16, top: 12 })

      Button('保存目标')
        .width('calc(100% - 32vp)').height(48).borderRadius(24)
        .backgroundColor('#FF6B35').fontColor(Color.White)
        .margin({ top: 16, left: 16, right: 16 })
        .onClick(()=> this.save())

      Column() {
        Text('达成进度（今日）').fontSize(16).fontWeight(FontWeight.Bold)
        Text(this.store.progressText).fontSize(14).fontColor('#666666').margin({ top: 8 })
        Progress({ value: this.store.goalProgress })
          .width('100%').margin({ top: 8 })
      }
      .backgroundColor(Color.White).borderRadius(12).padding(16)
      .margin({ left: 16, right: 16, top: 12 })
    }
    .width('100%').height('100%')
    .backgroundColor('#F5F5F5')
  }

  private save(): void {
    this.store.updateTargets(this.targetSteps, this.targetMinutes)
  }
}
