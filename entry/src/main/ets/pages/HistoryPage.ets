import { WorkoutStore, type WorkoutSession } from '../store/WorkoutStore'
import router from '@ohos.router'

interface PersonalRecords {
  longestDuration: number
  maxDistance: number
  bestScore: number
}

@Entry
@Component
export struct HistoryPage {
  private store: WorkoutStore = WorkoutStore.getInstance()
  @State filteredSessions: WorkoutSession[] = []
  @State selectedFilter: string = '全部' // 全部、跑步、骑行、游泳
  @State showCalendar: boolean = false
  @State totalSessions: number = 0
  @State totalDuration: number = 0
  @State totalDistance: number = 0
  @State mostFrequentType: string = '跑步'
  @State personalRecords: PersonalRecords = { longestDuration: 0, maxDistance: 0, bestScore: 0 }

  aboutToAppear() {
    this.store.loadFromStorage()
    this.applyFilter()
    this.calculateStatistics()
  }

  private applyFilter(): void {
    if (this.selectedFilter === '全部') {
      this.filteredSessions = [...this.store.sessions]
    } else {
      this.filteredSessions = this.store.sessions.filter(s => s.type === this.selectedFilter)
    }
  }

  private calculateStatistics(): void {
    this.totalSessions = this.store.sessions.length
    this.totalDuration = this.store.sessions.reduce((sum, s) => sum + s.duration, 0)
    this.totalDistance = this.store.sessions.reduce((sum, s) => sum + (s.distance || 0), 0)
    
    // 计算最常运动类型
    const typeCount: Record<string, number> = {}
    this.store.sessions.forEach(s => {
      typeCount[s.type] = (typeCount[s.type] || 0) + 1
    })
    let maxCount = 0
    const types = Object.keys(typeCount)
    types.forEach((type: string) => {
      if (typeCount[type] > maxCount) {
        maxCount = typeCount[type]
        this.mostFrequentType = type
      }
    })
    
    // 计算个人记录
    this.personalRecords.longestDuration = Math.max(...this.store.sessions.map(s => s.duration), 0)
    this.personalRecords.maxDistance = Math.max(...this.store.sessions.map(s => s.distance || 0), 0)
    this.personalRecords.bestScore = Math.max(...this.store.sessions.map(s => s.avgHeartRate || 0), 0)
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('历史记录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
        Blank()
        Button(this.showCalendar ? '列表' : '日历')
          .height(32)
          .fontSize(12)
          .backgroundColor('#E8F5E9')
          .fontColor('#4CAF50')
          .onClick(() => this.showCalendar = !this.showCalendar)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 12 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          // 统计卡片
          this.StatisticsSection()
          
          // 个人记录
          this.PersonalRecordsSection()
          
          // 筛选器
          this.FilterSection()
          
          // 记录列表
          if (this.showCalendar) {
            this.CalendarView()
          } else {
            this.RecordsList()
          }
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

  @Builder StatisticsSection() {
    Column() {
      Text('运动概览')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 12 })
      
      Row() {
        this.StatCard('总次数', `${this.totalSessions}`, '次', '🏃')
        this.StatCard('总时长', `${Math.floor(this.totalDuration / 60)}`, '分钟', '⏱️')
      }
      .justifyContent(FlexAlign.SpaceBetween)
      
      Row() {
        this.StatCard('总距离', `${(this.totalDistance / 1000).toFixed(1)}`, '公里', '📍')
        this.StatCard('最爱', this.mostFrequentType, '', this.getTypeIcon(this.mostFrequentType))
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder PersonalRecordsSection() {
    Column() {
      Row() {
        Text('🏆 个人记录')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('PR')
          .fontSize(10)
          .fontColor('#FF6B35')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .backgroundColor('#FFF3E0')
          .borderRadius(8)
      }
      .width('100%')
      .margin({ bottom: 12 })
      
      Row() {
        this.PRCard('最长时长', `${Math.floor(this.personalRecords.longestDuration / 60)}`, '分钟')
        this.PRCard('最远距离', `${(this.personalRecords.maxDistance / 1000).toFixed(2)}`, '公里')
        this.PRCard('最高心率', `${this.personalRecords.bestScore}`, 'bpm')
      }
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder FilterSection() {
    Column() {
      Text('筛选')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#666666')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 8 })
      
      Row() {
        this.FilterChip('全部')
        this.FilterChip('跑步')
        this.FilterChip('骑行')
        this.FilterChip('游泳')
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder FilterChip(label: string) {
    Text(label)
      .fontSize(14)
      .fontColor(this.selectedFilter === label ? Color.White : '#333333')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .backgroundColor(this.selectedFilter === label ? '#FF6B35' : '#F5F5F5')
      .borderRadius(16)
      .margin({ right: 8 })
      .onClick(() => {
        this.selectedFilter = label
        this.applyFilter()
      })
  }

  @Builder RecordsList() {
    Column() {
      if (this.filteredSessions.length === 0) {
        Column() {
          Text('📭')
            .fontSize(48)
            .margin({ bottom: 16 })
          Text('暂无运动记录')
            .fontSize(16)
            .fontColor('#999999')
          Text('开始你的第一次运动吧！')
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ top: 8 })
        }
        .width('100%')
        .padding(40)
        .justifyContent(FlexAlign.Center)
      } else {
        ForEach(this.filteredSessions, (session: WorkoutSession, index: number) => {
          this.SessionCard(session)
        }, (session: WorkoutSession) => session.id.toString())
      }
    }
    .width('100%')
    .margin({ top: 12, bottom: 16 })
  }

  @Builder SessionCard(session: WorkoutSession) {
    Column() {
      Row() {
        Text(this.getTypeIcon(session.type))
          .fontSize(32)
        
        Column() {
          Row() {
            Text(session.type)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
            
            if (session.duration === this.personalRecords.longestDuration) {
              Text('🏆')
                .fontSize(14)
                .margin({ left: 6 })
            }
          }
          
          Text(this.formatDateTime(session.startAt))
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .flexGrow(1)
        
        Column() {
          Text('›')
            .fontSize(24)
            .fontColor('#CCCCCC')
        }
      }
      .width('100%')
      
      Divider()
        .strokeWidth(1)
        .color('#F0F0F0')
        .margin({ top: 12, bottom: 12 })
      
      Row() {
        this.MetricBadge('⏱️', `${Math.floor(session.duration / 60)}分钟`)
        if (session.distance) {
          this.MetricBadge('📍', `${(session.distance / 1000).toFixed(2)}km`)
        }
        if (session.avgHeartRate) {
          this.MetricBadge('❤️', `${session.avgHeartRate} bpm`)
        }
        if (session.steps) {
          this.MetricBadge('👣', `${session.steps}步`)
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .margin({ left: 16, right: 16, top: 12 })
    .backgroundColor(Color.White)
    .borderRadius(12)
    .onClick(() => {
      router.pushUrl({
        url: 'pages/SessionDetailPage',
        params: { sessionId: session.id }
      })
    })
  }

  @Builder CalendarView() {
    Column() {
      Text('📅 日历视图')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 12 })
      
      // 简化的日历网格
      Grid() {
        ForEach(['一', '二', '三', '四', '五', '六', '日'], (day: string) => {
          GridItem() {
            Text(day)
              .fontSize(12)
              .fontColor('#999999')
          }
        })
        
        ForEach(Array.from<number, number>({ length: 30 }, (_: number, i: number) => i + 1), (day: number) => {
          GridItem() {
            this.CalendarDay(day)
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
      .width('100%')
      
      Text('💡 绿点表示有运动记录的日期')
        .fontSize(12)
        .fontColor('#999999')
        .margin({ top: 16 })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16, bottom: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder CalendarDay(day: number) {
    Stack() {
      Text(`${day}`)
        .fontSize(14)
        .fontColor('#333333')
      
      // 随机显示一些有运动的日期
      if (day % 3 === 0) {
        Circle()
          .width(6)
          .height(6)
          .fill('#4CAF50')
          .position({ x: '60%', y: '10%' })
      }
    }
    .width(40)
    .height(40)
    .backgroundColor(day % 3 === 0 ? '#E8F5E9' : '#F5F5F5')
    .borderRadius(8)
  }

  @Builder StatCard(label: string, value: string, unit: string, icon: string) {
    Column() {
      Text(icon)
        .fontSize(24)
        .margin({ bottom: 8 })
      
      Text(label)
        .fontSize(12)
        .fontColor('#999999')
      
      Row() {
        Text(value)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        if (unit) {
          Text(unit)
            .fontSize(10)
            .fontColor('#999999')
            .margin({ left: 4 })
        }
      }
      .margin({ top: 4 })
    }
    .width('48%')
    .padding(16)
    .backgroundColor('#F8F9FA')
    .borderRadius(8)
    .justifyContent(FlexAlign.Center)
  }

  @Builder PRCard(label: string, value: string, unit: string) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor('#999999')
      
      Row() {
        Text(value)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6B35')
        
        Text(unit)
          .fontSize(10)
          .fontColor('#999999')
          .margin({ left: 4 })
      }
      .margin({ top: 4 })
    }
    .width('31%')
    .padding(12)
    .backgroundColor('#FFF3E0')
    .borderRadius(8)
    .justifyContent(FlexAlign.Center)
  }

  @Builder MetricBadge(icon: string, text: string) {
    Row() {
      Text(icon)
        .fontSize(12)
      Text(text)
        .fontSize(12)
        .fontColor('#666666')
        .margin({ left: 4 })
    }
    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
    .backgroundColor('#F5F5F5')
    .borderRadius(12)
    .margin({ right: 8 })
  }

  private getTypeIcon(type: string): string {
    switch(type) {
      case '跑步': return '🏃'
      case '骑行': return '🚴'
      case '游泳': return '🏊'
      default: return '💪'
    }
  }

  private formatDateTime(timestamp: number): string {
    const date = new Date(timestamp)
    const month = date.getMonth() + 1
    const day = date.getDate()
    const hour = date.getHours()
    const minute = date.getMinutes()
    return `${month}月${day}日 ${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`
  }
}
