import { WorkoutStore, type WorkoutSession } from '../store/WorkoutStore'
import router from '@ohos.router'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct SessionDetailPage {
  private store: WorkoutStore = WorkoutStore.getInstance()
  @State session: WorkoutSession | null = null
  private sessionId: number = 0

  aboutToAppear() {
    this.store.loadFromStorage()
    const params = router.getParams() as Record<string, number>
    if (params && params['sessionId']) {
      this.sessionId = params['sessionId']
      this.loadSession()
    }
  }

  private loadSession(): void {
    this.session = this.store.sessions.find(s => s.id === this.sessionId) || null
  }

  private deleteSession(): void {
    AlertDialog.show({
      title: '删除确认',
      message: '确定要删除这条运动记录吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF4D4F',
        action: () => {
          // 从store中删除
          const index = this.store.sessions.findIndex(s => s.id === this.sessionId)
          if (index !== -1) {
            this.store.sessions.splice(index, 1)
            // 保存到AppStorage
            AppStorage.SetOrCreate('workout_sessions', JSON.stringify(this.store.sessions))
            promptAction.showToast({ message: '已删除运动记录' })
            router.back()
          }
        }
      }
    })
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor('#333333')
          .onClick(() => router.back())
        
        Text('运动详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
        
        Blank()
        
        Button('删除')
          .height(32)
          .fontSize(14)
          .fontColor('#FF4D4F')
          .backgroundColor('#FFEBEE')
          .onClick(() => this.deleteSession())
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)

      if (!this.session) {
        Column() {
          Text('未找到运动记录')
            .fontSize(16)
            .fontColor('#999999')
        }
        .width('100%')
        .flexGrow(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            // 运动类型和时间
            this.HeaderSection()
            
            // 核心数据
            this.MetricsSection()
            
            // 姿态数据
            if (this.session.correctCount !== undefined || this.session.incorrectCount !== undefined) {
              this.PostureSection()
            }
            
            // 心率数据
            if (this.session.avgHeartRate) {
              this.HeartRateSection()
            }
            
            // 姿态建议
            if (this.session.suggestions && this.session.suggestions.length > 0) {
              this.SuggestionsSection()
            }
          }
          .width('100%')
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder HeaderSection() {
    Column() {
      Text(this.getTypeIcon(this.session!.type))
        .fontSize(64)
        .margin({ bottom: 16 })
      
      Text(this.session!.type)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
      
      Text(this.formatDateTime(this.session!.startAt))
        .fontSize(14)
        .fontColor('#999999')
        .margin({ top: 8 })
      
      if (this.session!.endAt) {
        Text(`用时 ${this.formatDuration(this.session!.duration)}`)
          .fontSize(14)
          .fontColor('#666666')
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .padding({ top: 32, bottom: 32 })
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder MetricsSection() {
    Column() {
      Text('运动数据')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 })
      
      Row() {
        this.MetricCard('时长', this.formatDuration(this.session!.duration), '⏱️')
        if (this.session!.distance) {
          this.MetricCard('距离', `${(this.session!.distance / 1000).toFixed(2)} km`, '📍')
        } else {
          this.MetricCard('步数', `${this.session!.steps || 0}`, '👣')
        }
      }
      .justifyContent(FlexAlign.SpaceBetween)
      
      if (this.session!.calories) {
        Row() {
          this.MetricCard('卡路里', `${Math.floor(this.session!.calories)} 千卡`, '🔥')
          this.MetricCard('配速', this.session!.pace || 'N/A', '⚡')
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder PostureSection() {
    Column() {
      Text('姿态分析')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 })
      
      Row() {
        Column() {
          Text('✅')
            .fontSize(32)
            .margin({ bottom: 8 })
          Text('正确动作')
            .fontSize(12)
            .fontColor('#999999')
          Text(`${this.session!.correctCount || 0}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4CAF50')
            .margin({ top: 4 })
        }
        .width('48%')
        .padding(16)
        .backgroundColor('#E8F5E9')
        .borderRadius(12)
        
        Column() {
          Text('❌')
            .fontSize(32)
            .margin({ bottom: 8 })
          Text('错误动作')
            .fontSize(12)
            .fontColor('#999999')
          Text(`${this.session!.incorrectCount || 0}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF4D4F')
            .margin({ top: 4 })
        }
        .width('48%')
        .padding(16)
        .backgroundColor('#FFEBEE')
        .borderRadius(12)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      
      // 正确率
      if (this.getTotal() > 0) {
        Column() {
          Row() {
            Text('正确率')
              .fontSize(14)
              .fontColor('#666666')
            Blank()
            Text(`${this.getRate()}%`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.getRateColor())
          }
          .width('100%')
          
          Progress({ value: this.getRate(), total: 100 })
            .width('100%')
            .color(this.getRateColor())
            .margin({ top: 8 })
        }
        .width('100%')
        .padding(16)
        .margin({ top: 12 })
        .backgroundColor('#F8F9FA')
        .borderRadius(12)
      }
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder HeartRateSection() {
    Column() {
      Text('心率数据')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 })
      
      Row() {
        Column() {
          Text('❤️')
            .fontSize(24)
            .margin({ bottom: 8 })
          Text('平均心率')
            .fontSize(12)
            .fontColor('#999999')
          Text(`${this.session!.avgHeartRate}`)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
            .margin({ top: 4 })
          Text('bpm')
            .fontSize(10)
            .fontColor('#999999')
        }
        .width('48%')
        .padding(16)
        .backgroundColor('#FFF3E0')
        .borderRadius(12)
        
        Column() {
          Text('💓')
            .fontSize(24)
            .margin({ bottom: 8 })
          Text('心率区间')
            .fontSize(12)
            .fontColor('#999999')
          Text(this.getHeartRateZone(this.session!.avgHeartRate || 0))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B35')
            .margin({ top: 4 })
        }
        .width('48%')
        .padding(16)
        .backgroundColor('#FFF3E0')
        .borderRadius(12)
      }
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder SuggestionsSection() {
    Column() {
      Row() {
        Text('姿态建议')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text(`共 ${this.session!.suggestions!.length} 条`)
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')
      .margin({ bottom: 12 })
      
      ForEach(this.session!.suggestions || [], (suggestion: string, index: number) => {
        Row() {
          Text(`${index + 1}`)
            .fontSize(12)
            .fontColor(Color.White)
            .width(20)
            .height(20)
            .textAlign(TextAlign.Center)
            .backgroundColor('#FF6B35')
            .borderRadius(10)
          
          Text(suggestion)
            .fontSize(14)
            .fontColor('#333333')
            .flexGrow(1)
            .margin({ left: 12 })
        }
        .width('100%')
        .padding(12)
        .margin({ top: index === 0 ? 0 : 8 })
        .backgroundColor('#F8F9FA')
        .borderRadius(8)
      }, (suggestion: string, index: number) => `${suggestion}-${index}`)
    }
    .width('100%')
    .padding(16)
    .margin({ top: 12, left: 16, right: 16, bottom: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder MetricCard(label: string, value: string, icon: string) {
    Column() {
      Text(icon)
        .fontSize(32)
        .margin({ bottom: 8 })
      
      Text(label)
        .fontSize(12)
        .fontColor('#999999')
      
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 4 })
    }
    .width('48%')
    .padding(16)
    .backgroundColor('#F8F9FA')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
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
    const year = date.getFullYear()
    const month = date.getMonth() + 1
    const day = date.getDate()
    const hour = date.getHours()
    const minute = date.getMinutes()
    return `${year}年${month}月${day}日 ${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`
  }

  private formatDuration(seconds: number): string {
    const h = Math.floor(seconds / 3600)
    const m = Math.floor((seconds % 3600) / 60)
    const s = seconds % 60
    if (h > 0) {
      return `${h}小时${m}分钟`
    } else if (m > 0) {
      return `${m}分钟${s}秒`
    } else {
      return `${s}秒`
    }
  }

  private getHeartRateZone(hr: number): string {
    const maxHR = 220 - 25 // 假设年龄25
    const percentage = (hr / maxHR) * 100
    
    if (percentage < 50) return '休息'
    if (percentage < 65) return '燃脂'
    if (percentage < 75) return '有氧'
    if (percentage < 85) return '无氧'
    return '极限'
  }

  private getTotal(): number {
    if (!this.session) return 0
    return (this.session.correctCount || 0) + (this.session.incorrectCount || 0)
  }

  private getRate(): number {
    if (!this.session) return 0
    const total = this.getTotal()
    if (total === 0) return 0
    return Math.floor((this.session.correctCount || 0) / total * 100)
  }

  private getRateColor(): string {
    const rate = this.getRate()
    if (rate >= 80) return '#4CAF50'
    if (rate >= 60) return '#FF9800'
    return '#FF4D4F'
  }
}

