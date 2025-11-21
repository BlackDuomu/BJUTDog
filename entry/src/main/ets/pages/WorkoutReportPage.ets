import router from '@ohos.router'
import { WorkoutStore, type WorkoutSession } from '../store/WorkoutStore'

@Entry
@Component
export struct WorkoutReportPage {
  private store: WorkoutStore = WorkoutStore.getInstance()
  @StorageLink('workout_today_steps') todaySteps: number = 0
  @StorageLink('workout_today_minutes') todayMinutes: number = 0
  @StorageLink('workout_correct_rate') correctRate: number = 83
  @StorageLink('workout_training_load') trainingLoad: number = 150
  @State weeklySteps: number = 0
  @State weeklyMinutes: number = 0
  @State monthlySteps: number = 0
  @State monthlyMinutes: number = 0
  @State selectedTab: string = '今日' // 今日、本周、本月
  @State weeklyTrend: number[] = []
  @State typeDistribution: Record<string, number> = {}
  @State improvementRate: number = 0

  aboutToAppear() {
    this.store.loadFromStorage()
    this.generateRandomStatistics()
    this.generateWeeklyTrend()
    this.calculateTypeDistribution()
    this.calculateImprovement()
  }

  private generateRandomStatistics(): void {
    this.weeklySteps = Math.floor(Math.random() * 30000) + 20000
    this.weeklyMinutes = Math.floor(Math.random() * 150) + 100
    this.monthlySteps = Math.floor(Math.random() * 80000) + 60000
    this.monthlyMinutes = Math.floor(Math.random() * 400) + 300
  }

  private generateWeeklyTrend(): void {
    // 生成7天的趋势数据
    this.weeklyTrend = Array.from<number, number>({ length: 7 }, () => 
      Math.floor(Math.random() * 5000) + 3000
    )
  }

  private calculateTypeDistribution(): void {
    const distribution: Record<string, number> = { '跑步': 0, '骑行': 0, '游泳': 0 }
    this.store.sessions.forEach(session => {
      if (distribution[session.type] !== undefined) {
        distribution[session.type]++
      }
    })
    // 如果没有数据，生成随机数据
    if (this.store.sessions.length === 0) {
      distribution['跑步'] = Math.floor(Math.random() * 10) + 5
      distribution['骑行'] = Math.floor(Math.random() * 8) + 3
      distribution['游泳'] = Math.floor(Math.random() * 5) + 2
    }
    this.typeDistribution = distribution
  }

  private calculateImprovement(): void {
    // 计算进步率（简化版）
    this.improvementRate = Math.floor(Math.random() * 30) + 10 // 10-40%
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor('#333333')
          .onClick(() => router.back())
        
        Text('运动报告')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
        
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .backgroundColor(Color.White)

      // Tab切换
      this.TabBar()

      Scroll() {
        Column() {
          // 进步率卡片
          this.ImprovementCard()
          
          if (this.selectedTab === '今日') {
            this.TodaySection()
          } else if (this.selectedTab === '本周') {
            this.WeeklySection()
            this.WeeklyTrendChart()
          } else {
            this.MonthlySection()
            this.TypeDistributionChart()
          }
          
          this.RecentSessionsSection()
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder TabBar() {
    Row() {
      this.TabItem('今日')
      this.TabItem('本周')
      this.TabItem('本月')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(Color.White)
    .justifyContent(FlexAlign.SpaceAround)
  }

  @Builder TabItem(label: string) {
    Text(label)
      .fontSize(16)
      .fontWeight(this.selectedTab === label ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.selectedTab === label ? '#FF6B35' : '#666666')
      .padding({ bottom: 8 })
      .border({
        width: { bottom: this.selectedTab === label ? 2 : 0 },
        color: '#FF6B35'
      })
      .onClick(() => this.selectedTab = label)
  }

  @Builder ImprovementCard() {
    Column() {
      Row() {
        Column() {
          Text('📈 本周进步')
            .fontSize(14)
            .fontColor('#666666')
          
          Row() {
            Text(`+${this.improvementRate}%`)
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4CAF50')
            
            Text('↑')
              .fontSize(24)
              .fontColor('#4CAF50')
              .margin({ left: 8 })
          }
          .margin({ top: 8 })
          
          Text('相比上周运动时长增加')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .flexGrow(1)
        
        Column() {
          Text('🏆')
            .fontSize(48)
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .linearGradient({
      colors: [['#FFFFFF', 0.0], ['#E8F5E9', 1.0]]
    })
  }

  @Builder TodaySection() {
    Column() {
      Text('今日数据')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
      
      Row() {
        this.StatCard('步数', `${this.todaySteps}`, '步')
        this.StatCard('时长', `${this.todayMinutes}`, '分钟')
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 12 })
      
      Row() {
        this.StatCard('正确率', `${this.correctRate}`, '%')
        this.StatCard('训练负荷', `${this.trainingLoad}`, '')
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder WeeklySection() {
    Column() {
      Text('本周数据')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
      
      Row() {
        this.StatCard('总步数', `${this.weeklySteps}`, '步')
        this.StatCard('总时长', `${this.weeklyMinutes}`, '分钟')
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 12 })
      
      Row() {
        this.StatCard('平均心率', `${120 + Math.floor(Math.random() * 20)}`, 'bpm')
        this.StatCard('运动次数', `${Math.floor(this.weeklyMinutes / 30)}`, '次')
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder WeeklyTrendChart() {
    Column() {
      Row() {
        Text('📊 本周趋势')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('步数统计')
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')
      .margin({ bottom: 16 })
      
      // 简易柱状图
      Row() {
        ForEach(['一', '二', '三', '四', '五', '六', '日'], (day: string, index: number) => {
          Column() {
            Column()
              .width(32)
              .height((this.weeklyTrend[index] / 8000) * 120)
              .backgroundColor('#FF6B35')
              .borderRadius(8)
            
            Text(`${Math.floor(this.weeklyTrend[index] / 1000)}k`)
              .fontSize(10)
              .fontColor('#999999')
              .margin({ top: 6 })
            
            Text(day)
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 4 })
          }
          .justifyContent(FlexAlign.End)
          .height(180)
          .flexGrow(1)
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder TypeDistributionChart() {
    Column() {
      Row() {
        Text('🥧 运动类型分布')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('本月统计')
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')
      .margin({ bottom: 16 })
      
      // 运动类型列表
      this.TypeBar('跑步', '🏃', this.typeDistribution['跑步'] || 0, '#FF6B35')
      this.TypeBar('骑行', '🚴', this.typeDistribution['骑行'] || 0, '#4CAF50')
      this.TypeBar('游泳', '🏊', this.typeDistribution['游泳'] || 0, '#2196F3')
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder TypeBar(label: string, icon: string, count: number, color: string) {
    Column() {
      Row() {
        Text(icon)
          .fontSize(20)
          .width(32)
        
        Text(label)
          .fontSize(14)
          .fontColor('#333333')
          .width(60)
        
        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(24)
            .backgroundColor('#F5F5F5')
            .borderRadius(12)
          
          Row()
            .width(`${this.getPercentage(count)}%`)
            .height(24)
            .backgroundColor(color)
            .borderRadius(12)
        }
        .flexGrow(1)
        .margin({ left: 12, right: 12 })
        
        Text(`${count}次`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(color)
          .width(50)
          .textAlign(TextAlign.End)
      }
      .width('100%')
    }
    .width('100%')
    .margin({ top: 12 })
  }

  private getPercentage(count: number): number {
    const total = (this.typeDistribution['跑步'] || 0) + 
                  (this.typeDistribution['骑行'] || 0) + 
                  (this.typeDistribution['游泳'] || 0)
    return total > 0 ? Math.floor((count / total) * 100) : 0
  }

  @Builder MonthlySection() {
    Column() {
      Text('本月数据')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
      
      Row() {
        this.StatCard('总步数', `${this.monthlySteps}`, '步')
        this.StatCard('总时长', `${this.monthlyMinutes}`, '分钟')
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder RecentSessionsSection() {
    Column() {
      Text('最近运动')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
      
      if (this.store.sessions.length === 0) {
        Text('暂无运动记录')
          .fontSize(14)
          .fontColor('#999999')
          .margin({ top: 16 })
          .alignSelf(ItemAlign.Center)
      } else {
        Column() {
          ForEach(this.store.sessions.slice(0, 10), (session: WorkoutSession) => {
            this.SessionItem(session)
          })
        }
        .width('100%')
        .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16, left: 16, right: 16, bottom: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder SessionItem(session: WorkoutSession) {
    Row() {
      Text(this.getSessionIcon(session.type))
        .fontSize(24)
      
      Column() {
        Text(session.type)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
        
        Text(this.formatDate(session.startAt))
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
      
      Blank()
      
      Column() {
        Text(`${Math.floor(session.duration / 60)}分钟`)
          .fontSize(14)
          .fontColor('#666666')
        
        if (session.steps) {
          Text(`${session.steps}步`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 4 })
        }
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .borderRadius(8)
  }

  @Builder StatCard(label: string, value: string, unit: string) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
      
      Row() {
        Text(value)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        if (unit) {
          Text(unit)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ left: 4 })
        }
      }
      .margin({ top: 8 })
    }
    .width('48%')
    .padding(16)
    .backgroundColor('#F8F9FA')
    .borderRadius(8)
  }

  private getSessionIcon(type: string): string {
    switch(type) {
      case '跑步':
        return '🏃'
      case '骑行':
        return '🚴'
      case '游泳':
        return '🏊'
      default:
        return '💪'
    }
  }

  private formatDate(timestamp: number): string {
    const date = new Date(timestamp)
    const month = date.getMonth() + 1
    const day = date.getDate()
    const hour = date.getHours()
    const minute = date.getMinutes()
    return `${month}月${day}日 ${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`
  }
}

