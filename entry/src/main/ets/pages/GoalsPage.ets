import { GoalStore } from '../store/GoalStore'

@Entry
@Component
export struct GoalsPage {
  private store: GoalStore = GoalStore.getInstance()
  @State targetSteps: number = 10000
  @State targetMinutes: number = 30
  @State weeklyTargetSteps: number = 50000
  @State weeklyTargetMinutes: number = 150
  @State goalProgress: number = 0
  @State progressText: string = ''
  @State refreshKey: number = 0

  aboutToAppear() {
    this.refreshData()
  }
  
  onPageShow() {
    this.refreshData()
  }
  
  private refreshData(): void {
    this.store.loadFromStorage()
    this.targetSteps = this.store.dailyStepTarget
    this.targetMinutes = this.store.dailyMinutesTarget
    this.weeklyTargetSteps = (AppStorage.Get('weekly_target_steps') as number) || 50000
    this.weeklyTargetMinutes = (AppStorage.Get('weekly_target_minutes') as number) || 150
    this.goalProgress = this.store.goalProgress
    this.progressText = this.store.progressText
    this.refreshKey++
  }

  build() {
    Scroll() {
      Column() {
        Text('运动目标设置').fontSize(20).fontWeight(FontWeight.Bold).margin({ left: 16, top: 16 })

        Text('每日目标')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FF6B35')
          .margin({ left: 16, top: 24 })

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

        Text('每周目标')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FF6B35')
          .margin({ left: 16, top: 24 })

        Column() {
          Text('每周步数目标').fontSize(14)
          Slider({ value: this.weeklyTargetSteps, min: 10000, max: 150000, step: 5000 })
            .onChange((v:number)=> this.weeklyTargetSteps = Math.floor(v))
          Text(`${this.weeklyTargetSteps} 步`).fontSize(14).fontColor('#666666')
        }
        .backgroundColor(Color.White).borderRadius(12).padding(16)
        .margin({ left: 16, right: 16, top: 12 })

        Column() {
          Text('每周运动时长目标').fontSize(14)
          Slider({ value: this.weeklyTargetMinutes, min: 50, max: 600, step: 10 })
            .onChange((v:number)=> this.weeklyTargetMinutes = Math.floor(v))
          Text(`${this.weeklyTargetMinutes} 分钟`).fontSize(14).fontColor('#666666')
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
          Text(this.progressText).fontSize(14).fontColor('#666666').margin({ top: 8 })
          Progress({ value: this.goalProgress })
            .width('100%').margin({ top: 8 })
        }
        .backgroundColor(Color.White).borderRadius(12).padding(16)
        .margin({ left: 16, right: 16, top: 12 })
        .key(`progress_${this.refreshKey}`)

        this.ReminderSection()
      }
    }
    .scrollBar(BarState.Off)
    .width('100%').height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder ReminderSection() {
    Column() {
      Row() {
        Text(this.getReminderIcon()).fontSize(20).margin({ right: 8 })
        Text(this.getReminderTitle()).fontSize(16).fontWeight(FontWeight.Bold).fontColor(this.getReminderColor())
      }
      
      Text(this.getReminderMessage())
        .fontSize(14)
        .fontColor('#333333')
        .lineHeight(22)
        .margin({ top: 8 })
    }
    .width('100%')
    .padding(16)
    .margin({ left: 16, right: 16, top: 12 })
    .backgroundColor(this.getReminderBgColor())
    .borderRadius(12)
    .key(`reminder_${this.refreshKey}`)
  }

  private getReminderIcon(): string {
    if (this.goalProgress >= 1.0) {
      return '🎉'
    } else if (this.goalProgress >= 0.8) {
      return '💪'
    } else if (this.goalProgress >= 0.5) {
      return '⚡'
    } else {
      return '🔥'
    }
  }

  private getReminderTitle(): string {
    if (this.goalProgress >= 1.0) {
      return '目标达成！'
    } else if (this.goalProgress >= 0.8) {
      return '快达成了！'
    } else if (this.goalProgress >= 0.5) {
      return '继续加油！'
    } else {
      return '还需努力！'
    }
  }

  private getReminderMessage(): string {
    const progressPercent = Math.round(this.goalProgress * 100)
    
    if (this.goalProgress >= 1.0) {
      return '恭喜你完成了今日的运动目标！坚持就是胜利，明天继续保持！'
    } else if (this.goalProgress >= 0.8) {
      return `已完成${progressPercent}%，你离目标只差一步了！再坚持一下，今天的目标就能完成啦！`
    } else if (this.goalProgress >= 0.5) {
      return `已完成${progressPercent}%，已经超过一半了！保持这个节奏，你一定能完成今日目标！`
    } else if (this.goalProgress >= 0.2) {
      return `已完成${progressPercent}%，现在开始运动还来得及！每一步都算数，让我们一起加油吧！`
    } else {
      return `今天才完成${progressPercent}%，时间还很充裕！现在就开始运动，向着目标前进！`
    }
  }

  private getReminderColor(): string {
    if (this.goalProgress >= 1.0) {
      return '#4CAF50'
    } else if (this.goalProgress >= 0.8) {
      return '#FF9800'
    } else if (this.goalProgress >= 0.5) {
      return '#2196F3'
    } else {
      return '#FF5722'
    }
  }

  private getReminderBgColor(): string {
    if (this.goalProgress >= 1.0) {
      return '#E8F5E9'
    } else if (this.goalProgress >= 0.8) {
      return '#FFF3E0'
    } else if (this.goalProgress >= 0.5) {
      return '#E3F2FD'
    } else {
      return '#FFEBEE'
    }
  }

  private save(): void {
    this.store.updateTargets(this.targetSteps, this.targetMinutes)
    AppStorage.SetOrCreate('weekly_target_steps', this.weeklyTargetSteps)
    AppStorage.SetOrCreate('weekly_target_minutes', this.weeklyTargetMinutes)
    this.goalProgress = this.store.goalProgress
    this.progressText = this.store.progressText
    this.refreshKey++
  }
}
