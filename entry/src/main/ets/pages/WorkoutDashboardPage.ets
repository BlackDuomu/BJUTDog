import router from '@ohos.router'
import { WorkoutStore, WorkoutSession } from '../store/WorkoutStore'
import { PostureEngineMock } from '../common/PostureEngineMock'

@Entry
@Component
export struct WorkoutDashboardPage {
  private store: WorkoutStore = WorkoutStore.getInstance()
  private summary = this.store.getSummary()
  @State refreshing: boolean = false
  @State metricsLoaded: boolean = false
  private metricHandleRunning: boolean = false

  aboutToAppear() {
    this.store.loadFromStorage()
    this.summary = this.store.getSummary()
    if (!this.metricsLoaded) {
      this.initializeDashboard()
    }
  }

  aboutToDisappear() {
    if (this.metricHandleRunning) {
      PostureEngineMock.stop()
      this.metricHandleRunning = false
      this.metricsLoaded = false
    }
  }

  private initializeDashboard(): void {
    PostureEngineMock.start((metricUpdate) => {
      this.store.updateLiveMetrics(metricUpdate)
    }, (suggestion) => {
      this.store.pushSuggestion(suggestion)
    })
    this.metricsLoaded = true
    this.metricHandleRunning = true
  }

  build() {
    Scroll() {
      Column() {
        this.RenderHeader()
        this.RenderWorkoutCards()
        this.RenderPostureSection()
      }
      .width('100%')
    }
    .scrollBar(BarState.Off)
    .backgroundColor('#F5F5F5')
    .width('100%')
    .height('100%')
  }

  @Builder RenderHeader() {
    Column() {
      Row() {
        Column() {
          Text('AI 智能运动仪表盘')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Text('实时掌握今日运动表现')
            .fontSize(13)
            .fontColor('#888888')
            .margin({ top: 4 })
        }
        .flexGrow(1)
        Button(this.refreshing ? '刷新中' : '刷新')
          .height(32)
          .backgroundColor('#E8F2FF')
          .fontColor('#1D5CFF')
          .padding({ left: 12, right: 12 })
          .borderRadius(16)
          .onClick(() => this.handleRefresh())
      }
      .margin({ left: 16, right: 16, top: 16 })
      this.SummaryCards()
      this.ActionButtons()
    }
  }

  @Builder RenderWorkoutCards() {
    Column() {
      this.GoalsSection()
      this.MetricsGrid()
      this.TrendPreview()
      this.QuickEntrySection()
    }
  }

  @Builder RenderPostureSection() {
    Column() {
      this.RecentSessions()
    }
    .padding({ bottom: 32 })
  }

  private handleRefresh(): void {
    if (this.refreshing) {
      return
    }
    this.refreshing = true
    setTimeout(() => {
      this.store.refreshStats()
      this.summary = this.store.getSummary()
      this.refreshing = false
    }, 800)
  }

  @Builder SummaryCards() {
    Column() {
      Row() {
        this.MetricCard('今日步数', `${this.summary.todaySteps}`)
        this.MetricCard('运动时长', `${this.summary.todayMinutes} 分钟`)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      Row() {
        this.MetricCard('动作正确率', `${this.summary.correctRate}%`)
        this.MetricCard('训练负荷', `${this.summary.trainingLoad}`)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      Text(this.summary.reminderText)
        .fontSize(13)
        .fontColor('#666666')
        .margin({ top: 12 })
    }
    .margin({ top: 16, left: 16, right: 16 })
  }

  @Builder ActionButtons() {
    Column() {
      Button('开始运动')
        .width('calc(100% - 32vp)')
        .height(48)
        .backgroundColor('#FF6B35')
        .fontColor(Color.White).borderRadius(24)
        .margin({ top: 16, left: 16, right: 16 })
        .onClick(() => router.pushUrl({ url: 'pages/WorkoutSessionPage' }))

      Button('查看历史')
        .width('calc(100% - 32vp)')
        .height(48)
        .backgroundColor(Color.White)
        .fontColor('#333333').borderRadius(24)
        .margin({ top: 12, left: 16, right: 16 })
        .onClick(() => router.pushUrl({ url: 'pages/HistoryPage' }))

      Button('设置目标')
        .width('calc(100% - 32vp)')
        .height(48)
        .backgroundColor(Color.White)
        .fontColor('#333333').borderRadius(24)
        .margin({ top: 12, left: 16, right: 16 })
        .onClick(() => router.pushUrl({ url: 'pages/GoalsPage' }))
    }
  }

  @Builder GoalsSection() {
    Column() {
      Text('目标进度')
        .fontSize(18).fontWeight(FontWeight.Bold)
        .margin({ left: 16, top: 24 })
      // 简易占位进度
      Progress({ value: this.store.goalProgress })
        .width('calc(100% - 32vp)')
        .margin({ left: 16, right: 16, top: 8 })
    }
  }

  @Builder MetricsGrid() {
    Column() {
      Text('生理指标')
        .fontSize(18).fontWeight(FontWeight.Bold)
      Row() {
        this.MetricCard('平均心率', `${this.summary.avgHeartRate} bpm`)
        this.MetricCard('静息心率', `${this.summary.restingHeartRate} bpm`)
      }
    }
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder TrendPreview() {
    Column() {
      Text('趋势分析').fontSize(18).fontWeight(FontWeight.Bold)
      Text('近几日动作正确率概况（Mock数据）').fontSize(12).fontColor('#999999').margin({ top: 4 })
      Progress({ value: this.store.goalProgress })
        .width('100%')
        .margin({ top: 12 })
      Text(this.store.latestInsight)
        .fontSize(13)
        .fontColor('#666666')
        .margin({ top: 8 })
    }
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder QuickEntrySection() {
    Column() {
      Text('快速入口').fontSize(18).fontWeight(FontWeight.Bold)
      Row() {
        this.QuickEntry('训练计划', '#FFEFE3', () => router.pushUrl({ url: 'pages/TrainingPlanPage' }))
        this.QuickEntry('恢复评估', '#E8F5FF', () => router.pushUrl({ url: 'pages/RecoveryPage' }))
        this.QuickEntry('趋势预测', '#F3E8FF', () => router.pushUrl({ url: 'pages/PredictionPage' }))
      }
    }
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder QuickEntry(title: string, color: string, onTap: () => void) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontColor('#333333')
        .margin({ top: 6 })
    }
    .width('32%')
    .height(72)
    .borderRadius(12)
    .backgroundColor(color)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(onTap)
  }

  @Builder RecentSessions() {
    Column() {
      Text('最近记录')
        .fontSize(18).fontWeight(FontWeight.Bold)
        .margin({ left: 16, top: 24 })

      ForEach(this.store.recentSessions, (session: WorkoutSession, index: number) => {
        Column() {
          Text(`${session.type} · ${Math.floor(session.duration/60)}分钟 · 心率${session.avgHeartRate || 0}`)
            .fontSize(14).fontColor('#333333')
          Text(new Date(session.startAt).toLocaleString())
            .fontSize(12).fontColor('#888888')
        }
        .backgroundColor(Color.White)
        .borderRadius(12)
        .padding(16)
        .margin({ left: 16, right: 16, top: 12 })
      }, (session: WorkoutSession, index: number) => session.id.toString())
    }
  }

  @Builder MetricCard(title: string, value: string) {
    Column() {
      Text(title).fontSize(12).fontColor('#666666')
      Text(value).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#333333').margin({ top: 6 })
    }
    .width('48%').height(80).padding(16)
    .backgroundColor(Color.White).borderRadius(12)
  }
}
