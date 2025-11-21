import { WorkoutStore, type WorkoutSession } from '../store/WorkoutStore'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct WorkoutSessionPage {
  private store: WorkoutStore = WorkoutStore.getInstance()
  @State running: boolean = false
  @State paused: boolean = false
  @State locked: boolean = false
  @State useCamera: boolean = true
  @State useWatch: boolean = false
  @State selectedType: string = '跑步'
  @State currentPace: string = '0:00'
  @State currentCadence: number = 0
  @State currentHeartRate: number = 0
  @State suggestions: string[] = []
  @State currentAnalysis: string = ''
  @State refreshKey: number = 0
  
  // 新增状态
  @State elapsedSeconds: number = 0
  @State distance: number = 0 // 公里
  @State calories: number = 0
  @State postureScore: number = 85 // 姿态评分
  @State targetType: string = '' // 'time' | 'distance' | 'calories'
  @State targetValue: number = 0
  @State currentSuggestionIndex: number = 0
  @State showGoalSetting: boolean = false
  @State tempGoalType: string = 'time'
  @State tempGoalValue: number = 30
  @State lastMilestone: number = 0 // 上次提醒的里程碑
  
  private metricsTimer?: number
  private suggestionTimer?: number
  private analysisTimer?: number
  private clockTimer?: number
  private suggestionRotateTimer?: number

  build() {
    Stack() {
      Scroll() {
        Column() {
          if (!this.running) {
            // 运动类型与设备选择
            this.SessionHeader()
            this.GoalSettingSection()
            Button('开始运动')
              .width('calc(100% - 32vp)').height(48).borderRadius(24)
              .backgroundColor('#FF6B35').fontColor(Color.White)
              .margin({ top: 16, left: 16, right: 16, bottom: 16 })
              .onClick(() => this.start())
          } else {
            // 运动中界面
            this.TimerDisplay()
            this.SummaryMetrics()
            this.LiveMetrics()
            this.HeartRateZone()
            this.PostureScoreSection()
            this.AnalysisSection()
            this.SuggestionsCarousel()
            this.ControlButtons()
          }
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .width('100%').height('100%')
      .backgroundColor('#F5F5F5')
      
      // 锁屏遮罩
      if (this.locked) {
        this.LockScreen()
      }
    }
    .width('100%').height('100%')
  }

  @Builder SessionHeader() {
    Column() {
      Text('选择运动与设备').fontSize(18).fontWeight(FontWeight.Bold)
      Row() {
        this.WorkoutTypeRadio('跑步')
        this.WorkoutTypeRadio('骑行')
        this.WorkoutTypeRadio('游泳')
      }
      .margin({ top: 12 })

      Row() {
        this.DeviceCheckbox('camera', '📹 使用摄像头', this.useCamera, (checked: boolean) => this.useCamera = checked)
        this.DeviceCheckbox('watch', '⌚ 连接手表', this.useWatch, (checked: boolean) => this.useWatch = checked)
      }.margin({ top: 12 })

      if (!this.useCamera && !this.useWatch) {
        Text('请至少选择一个：摄像头 或 手表').fontSize(12).fontColor('#FF4D4F').margin({ top: 8 })
      }
    }
    .backgroundColor(Color.White).borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
    .padding(16)
  }
  
  @Builder GoalSettingSection() {
    Column() {
      Row() {
        Text('运动目标').fontSize(18).fontWeight(FontWeight.Bold)
        Blank()
        if (this.targetType) {
          Text('✓ 已设置').fontSize(12).fontColor('#4CAF50')
        } else {
          Text('未设置').fontSize(12).fontColor('#999999')
        }
      }
      .width('100%')
      
      if (!this.showGoalSetting && !this.targetType) {
        Button('设置目标')
          .width('100%').height(40).borderRadius(20)
          .backgroundColor('#E8F5E9').fontColor('#4CAF50')
          .margin({ top: 12 })
          .onClick(() => this.showGoalSetting = true)
      } else if (this.showGoalSetting) {
        Column() {
          Row() {
            Text('目标类型:').fontSize(14).margin({ right: 12 })
            Button(this.tempGoalType === 'time' ? '✓ 时间' : '时间')
              .height(32).fontSize(12)
              .backgroundColor(this.tempGoalType === 'time' ? '#FF6B35' : '#F5F5F5')
              .fontColor(this.tempGoalType === 'time' ? Color.White : '#333333')
              .onClick(() => this.tempGoalType = 'time')
            Button(this.tempGoalType === 'distance' ? '✓ 距离' : '距离')
              .height(32).fontSize(12).margin({ left: 8 })
              .backgroundColor(this.tempGoalType === 'distance' ? '#FF6B35' : '#F5F5F5')
              .fontColor(this.tempGoalType === 'distance' ? Color.White : '#333333')
              .onClick(() => this.tempGoalType = 'distance')
            Button(this.tempGoalType === 'calories' ? '✓ 卡路里' : '卡路里')
              .height(32).fontSize(12).margin({ left: 8 })
              .backgroundColor(this.tempGoalType === 'calories' ? '#FF6B35' : '#F5F5F5')
              .fontColor(this.tempGoalType === 'calories' ? Color.White : '#333333')
              .onClick(() => this.tempGoalType = 'calories')
          }
          .margin({ top: 12 })
          
          Row() {
            Text('目标值:').fontSize(14).margin({ right: 12 })
            TextInput({ text: `${this.tempGoalValue}` })
              .width(100).height(32)
              .type(InputType.Number)
              .onChange((val) => this.tempGoalValue = parseInt(val) || 0)
            Text(this.getGoalUnit()).fontSize(12).fontColor('#666666').margin({ left: 8 })
          }
          .margin({ top: 12 })
          
          Row() {
            Button('取消')
              .width('48%').height(36).borderRadius(18)
              .backgroundColor('#F5F5F5').fontColor('#333333')
              .onClick(() => this.showGoalSetting = false)
            Button('确定')
              .width('48%').height(36).borderRadius(18)
              .backgroundColor('#FF6B35').fontColor(Color.White)
              .onClick(() => {
                this.targetType = this.tempGoalType
                this.targetValue = this.tempGoalValue
                this.showGoalSetting = false
                promptAction.showToast({ message: '目标设置成功！' })
              })
          }
          .justifyContent(FlexAlign.SpaceBetween)
          .width('100%')
          .margin({ top: 12 })
        }
      } else if (this.targetType) {
        Row() {
          Text(`${this.getGoalTypeText()}: ${this.targetValue} ${this.getGoalUnit()}`)
            .fontSize(14).fontColor('#333333').flexGrow(1)
          Button('修改')
            .height(32).fontSize(12)
            .backgroundColor('#F5F5F5').fontColor('#666666')
            .onClick(() => {
              this.tempGoalType = this.targetType
              this.tempGoalValue = this.targetValue
              this.showGoalSetting = true
            })
        }
        .width('100%')
        .padding(12)
        .margin({ top: 12 })
        .backgroundColor('#F8F9FA')
        .borderRadius(8)
      }
    }
    .backgroundColor(Color.White).borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
    .padding(16)
  }
  
  @Builder TimerDisplay() {
    Column() {
      Text(this.formatTime(this.elapsedSeconds))
        .fontSize(48)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B35')
        .fontFamily('monospace')
      
      if (this.targetType) {
        Row() {
          Text('目标: ')
            .fontSize(12)
            .fontColor('#999999')
          Text(`${this.getProgressText()}`)
            .fontSize(12)
            .fontColor('#666666')
        }
        .margin({ top: 4 })
      }
      
      if (this.paused) {
        Text('已暂停')
          .fontSize(14)
          .fontColor('#FF9800')
          .margin({ top: 8 })
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
          .backgroundColor('#FFF3E0')
          .borderRadius(12)
      }
    }
    .width('100%')
    .padding({ top: 20, bottom: 12 })
    .backgroundColor(Color.White)
  }
  
  @Builder SummaryMetrics() {
    Row() {
      Column() {
        Text('距离').fontSize(12).fontColor('#999999')
        Text(`${this.distance.toFixed(2)}`).fontSize(20).fontWeight(FontWeight.Bold).margin({ top: 4 })
        Text('公里').fontSize(10).fontColor('#999999')
      }
      .width('33%')
      
      Column() {
        Text('卡路里').fontSize(12).fontColor('#999999')
        Text(`${Math.floor(this.calories)}`).fontSize(20).fontWeight(FontWeight.Bold).margin({ top: 4 })
        Text('千卡').fontSize(10).fontColor('#999999')
      }
      .width('33%')
      
      Column() {
        Text('配速').fontSize(12).fontColor('#999999')
        Text(this.currentPace).fontSize(20).fontWeight(FontWeight.Bold).margin({ top: 4 })
        if (this.selectedType === '跑步') {
          Text('/km').fontSize(10).fontColor('#999999')
        } else if (this.selectedType === '骑行') {
          Text('km/h').fontSize(10).fontColor('#999999')
        } else {
          Text('/100m').fontSize(10).fontColor('#999999')
        }
      }
      .width('33%')
    }
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 12 })
  }
  
  @Builder HeartRateZone() {
    Column() {
      Row() {
        Text('心率区间').fontSize(16).fontWeight(FontWeight.Bold)
        Blank()
        Text(this.getHeartRateZone())
          .fontSize(12)
          .fontColor(Color.White)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor(this.getHeartRateZoneColor())
          .borderRadius(10)
      }
      .width('100%')
      
      // 心率进度条
      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(24)
          .borderRadius(12)
          .linearGradient({
            colors: [
              ['#9E9E9E', 0.0],   // 休息 <100
              ['#2196F3', 0.2],   // 燃脂 100-130
              ['#4CAF50', 0.4],   // 有氧 130-150
              ['#FF9800', 0.7],   // 无氧 150-170
              ['#F44336', 1.0]    // 极限 >170
            ]
          })
        
        // 当前心率指示器
        Column()
          .width(3)
          .height(30)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 4, color: '#00000040' })
          .position({ x: `${this.getHeartRatePosition()}%`, y: -3 })
      }
      .width('100%')
      .height(24)
      .margin({ top: 12 })
      
      Row() {
        Text(`${this.currentHeartRate} bpm`)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getHeartRateZoneColor())
        Blank()
        Column() {
          Text('最大心率').fontSize(10).fontColor('#999999')
          Text(`${this.getMaxHeartRate()} bpm`).fontSize(12).fontColor('#666666')
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 12 })
  }
  
  @Builder PostureScoreSection() {
    Column() {
      Row() {
        Text('姿态评分').fontSize(16).fontWeight(FontWeight.Bold)
        Blank()
        Text(`${this.postureScore}`)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getScoreColor())
        Text('/100')
          .fontSize(14)
          .fontColor('#999999')
          .margin({ left: 4 })
      }
      .width('100%')
      
      Progress({ value: this.postureScore, total: 100 })
        .width('100%')
        .color(this.getScoreColor())
        .margin({ top: 12 })
      
      Text(this.getScoreDescription())
        .fontSize(12)
        .fontColor('#666666')
        .margin({ top: 8 })
    }
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 12 })
  }
  
  @Builder SuggestionsCarousel() {
    Column() {
      Row() {
        Text('姿态建议').fontSize(16).fontWeight(FontWeight.Bold)
        Blank()
        Text(`${this.currentSuggestionIndex + 1}/${this.suggestions.length || 1}`)
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')
      
      if (this.suggestions.length > 0) {
        Column() {
          Row() {
            Text('💡').fontSize(20).margin({ right: 12 })
            Text(this.suggestions[this.currentSuggestionIndex])
              .fontSize(14)
              .fontColor('#333333')
              .lineHeight(22)
              .flexGrow(1)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#F8F9FA')
          .borderRadius(12)
          
          Row() {
            Button('上一条')
              .height(32)
              .fontSize(12)
              .backgroundColor(Color.White)
              .fontColor('#666666')
              .border({ width: 1, color: '#E0E0E0' })
              .borderRadius(16)
              .enabled(this.suggestions.length > 1)
              .onClick(() => {
                this.currentSuggestionIndex = (this.currentSuggestionIndex - 1 + this.suggestions.length) % this.suggestions.length
              })
            Blank()
            Button('下一条')
              .height(32)
              .fontSize(12)
              .backgroundColor(Color.White)
              .fontColor('#666666')
              .border({ width: 1, color: '#E0E0E0' })
              .borderRadius(16)
              .enabled(this.suggestions.length > 1)
              .onClick(() => {
                this.currentSuggestionIndex = (this.currentSuggestionIndex + 1) % this.suggestions.length
              })
          }
          .width('100%')
          .margin({ top: 8 })
        }
      } else {
        Text('暂无建议')
          .fontSize(14)
          .fontColor('#999999')
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding(20)
      }
    }
    .backgroundColor(Color.White)
    .borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 12 })
  }
  
  @Builder ControlButtons() {
    Column() {
      Row() {
        Button(this.paused ? '继续' : '暂停')
          .width('48%')
          .height(48)
          .borderRadius(24)
          .backgroundColor(this.paused ? '#4CAF50' : '#FF9800')
          .fontColor(Color.White)
          .onClick(() => this.togglePause())
        
        Button(this.locked ? '🔒 已锁定' : '🔓 锁屏')
          .width('48%')
          .height(48)
          .borderRadius(24)
          .backgroundColor('#E0E0E0')
          .fontColor('#333333')
          .onClick(() => this.locked = !this.locked)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('calc(100% - 32vp)')
      .margin({ left: 16, right: 16, top: 16 })
      
      Button('结束运动')
        .width('calc(100% - 32vp)')
        .height(48)
        .borderRadius(24)
        .backgroundColor('#FF4D4F')
        .fontColor(Color.White)
        .margin({ top: 12, left: 16, right: 16, bottom: 32 })
        .onClick(() => this.confirmStop())
    }
  }
  
  @Builder LockScreen() {
    Column() {
      Column() {
        Text('🔒')
          .fontSize(48)
          .margin({ bottom: 16 })
        Text('屏幕已锁定')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
        Text('防止误触')
          .fontSize(14)
          .fontColor('#CCCCCC')
          .margin({ top: 4 })
        
        Button('解锁')
          .width(120)
          .height(48)
          .borderRadius(24)
          .backgroundColor(Color.White)
          .fontColor('#333333')
          .margin({ top: 32 })
          .onClick(() => this.locked = false)
      }
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0, 0, 0, 0.85)')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder WorkoutTypeRadio(label: string) {
    Row() {
      Radio({ value: label, group: 'sport' })
        .checked(this.selectedType === label)
        .onChange((isChecked: boolean) => {
          if (isChecked) {
            this.selectedType = label
          }
        })
      Text(label).margin({ left: 8, right: 16 })
    }
  }

  @Builder DeviceCheckbox(name: string, label: string, value: boolean, handler: (checked: boolean) => void) {
    Row() {
      Checkbox({ group: 'device', name })
        .select(value)
        .onChange((checked: boolean)=> handler(checked))
      Text(label).margin({ left: 8, right: 24 })
    }
  }

  @Builder LiveMetrics() {
    Column() {
      Text('实时指标').fontSize(18).fontWeight(FontWeight.Bold)
      Row() {
        Column() {
          Text(this.getMetricLabel1()).fontSize(12).fontColor('#666666')
          Text(this.currentPace).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#333333').margin({ top: 6 })
          if (this.selectedType === '跑步') {
            Text('/km').fontSize(10).fontColor('#999999')
          } else if (this.selectedType === '游泳') {
            Text('/100m').fontSize(10).fontColor('#999999')
          } else if (this.selectedType === '骑行') {
            Text('km/h').fontSize(10).fontColor('#999999')
          }
        }.width('32%')
        
        Column() {
          Text(this.getMetricLabel2()).fontSize(12).fontColor('#666666')
          Text(`${this.currentCadence}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#333333').margin({ top: 6 })
          if (this.selectedType === '骑行') {
            Text('rpm').fontSize(10).fontColor('#999999')
          } else {
            Text('spm').fontSize(10).fontColor('#999999')
          }
        }.width('32%')
        
        Column() {
          Text('心率').fontSize(12).fontColor('#666666')
          Text(`${this.currentHeartRate}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#333333').margin({ top: 6 })
          Text('bpm').fontSize(10).fontColor('#999999')
        }.width('32%')
      }.margin({ top: 12 })
    }
    .backgroundColor(Color.White).borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 16 })
    .key(`metrics_${this.refreshKey}`)
  }
  
  private getMetricLabel1(): string {
    if (this.selectedType === '跑步') {
      return '配速'
    } else if (this.selectedType === '骑行') {
      return '速度'
    } else {
      return '配速'
    }
  }
  
  private getMetricLabel2(): string {
    if (this.selectedType === '跑步') {
      return '步频'
    } else if (this.selectedType === '骑行') {
      return '踏频'
    } else {
      return '划频'
    }
  }

  @Builder AnalysisSection() {
    Column() {
      Row() {
        Text('关联分析').fontSize(18).fontWeight(FontWeight.Bold)
        Text('步态·生理').fontSize(12).fontColor('#FF6B35').margin({ left: 8 })
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor('#FFF3E0')
          .borderRadius(4)
      }
      
      if (this.currentAnalysis) {
        Row() {
          Text('📊').fontSize(16).margin({ right: 8 })
          Text(this.currentAnalysis)
            .fontSize(14)
            .fontColor('#333333')
            .lineHeight(22)
            .flexGrow(1)
        }
        .width('100%')
        .padding(12)
        .margin({ top: 12 })
        .backgroundColor('#F8F9FA')
        .borderRadius(8)
      }
    }
    .backgroundColor(Color.White).borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 16 })
  }


  private start(): void {
    if (!this.useCamera && !this.useWatch) {
      return
    }
    this.store.beginSession(this.selectedType)
    this.running = true
    this.paused = false
    this.locked = false
    
    // 重置数据
    this.elapsedSeconds = 0
    this.distance = 0
    this.calories = 0
    this.postureScore = 85
    this.lastMilestone = 0
    this.initMetricsByType()
    this.suggestions = []
    this.currentAnalysis = ''
    this.refreshKey = 0
    this.currentSuggestionIndex = 0
    
    this.updateMetrics()
    this.updateAnalysis()
    
    // 启动定时器
    this.clockTimer = setInterval(() => {
      if (!this.paused) {
        this.elapsedSeconds++
        this.updateDistance()
        this.updateCalories()
        this.checkMilestone()
      }
    }, 1000)
    
    this.metricsTimer = setInterval(() => {
      if (!this.paused) {
        this.updateMetrics()
      }
    }, 800)
    
    this.suggestionTimer = setInterval(() => {
      if (!this.paused) {
        this.updateSuggestion()
      }
    }, 8000)
    
    this.analysisTimer = setInterval(() => {
      if (!this.paused) {
        this.updateAnalysis()
      }
    }, 8000)
    
    this.suggestionRotateTimer = setInterval(() => {
      if (!this.paused && this.suggestions.length > 1) {
        this.currentSuggestionIndex = (this.currentSuggestionIndex + 1) % this.suggestions.length
      }
    }, 5000)
  }
  
  private togglePause(): void {
    this.paused = !this.paused
    if (this.paused) {
      promptAction.showToast({ message: '运动已暂停' })
    } else {
      promptAction.showToast({ message: '继续运动' })
    }
  }
  
  private confirmStop(): void {
    AlertDialog.show({
      title: '结束运动',
      message: `确定结束本次运动吗？\n已运动 ${this.formatTime(this.elapsedSeconds)}`,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确定',
        action: () => {
          this.stop()
        }
      }
    })
  }
  
  private formatTime(seconds: number): string {
    const h = Math.floor(seconds / 3600)
    const m = Math.floor((seconds % 3600) / 60)
    const s = seconds % 60
    return `${h.toString().padStart(2, '0')}:${m.toString().padStart(2, '0')}:${s.toString().padStart(2, '0')}`
  }
  
  private getGoalTypeText(): string {
    if (this.targetType === 'time') return '时间'
    if (this.targetType === 'distance') return '距离'
    if (this.targetType === 'calories') return '卡路里'
    return ''
  }
  
  private getGoalUnit(): string {
    if (this.tempGoalType === 'time') return '分钟'
    if (this.tempGoalType === 'distance') return '公里'
    if (this.tempGoalType === 'calories') return '千卡'
    return ''
  }
  
  private getProgressText(): string {
    if (this.targetType === 'time') {
      const progress = Math.floor(this.elapsedSeconds / 60)
      return `${progress}/${this.targetValue} 分钟`
    } else if (this.targetType === 'distance') {
      return `${this.distance.toFixed(2)}/${this.targetValue} 公里`
    } else if (this.targetType === 'calories') {
      return `${Math.floor(this.calories)}/${this.targetValue} 千卡`
    }
    return ''
  }
  
  private updateDistance(): void {
    // 根据配速估算距离
    if (this.selectedType === '跑步') {
      const paceSeconds = this.parsePaceToSeconds(this.currentPace)
      if (paceSeconds > 0) {
        const kmPerSecond = 1 / paceSeconds
        this.distance += kmPerSecond
      }
    } else if (this.selectedType === '骑行') {
      const speedKmH = parseInt(this.currentPace)
      const kmPerSecond = speedKmH / 3600
      this.distance += kmPerSecond
    } else if (this.selectedType === '游泳') {
      const paceSeconds = this.parsePaceToSeconds(this.currentPace)
      if (paceSeconds > 0) {
        const kmPerSecond = 0.1 / paceSeconds
        this.distance += kmPerSecond
      }
    }
  }
  
  private updateCalories(): void {
    // 简单的卡路里估算: 基于心率和时间
    const weight = 70 // 假设体重70kg
    const hrPercentage = this.currentHeartRate / this.getMaxHeartRate()
    const met = 3 + hrPercentage * 12 // MET值估算
    const caloriesPerSecond = (met * weight * 3.5) / (200 * 60)
    this.calories += caloriesPerSecond
  }
  
  private checkMilestone(): void {
    // 检查里程碑（每1km或每10分钟）
    const distanceKm = Math.floor(this.distance)
    const timeMin = Math.floor(this.elapsedSeconds / 60)
    
    if (distanceKm > this.lastMilestone && distanceKm % 1 === 0) {
      this.lastMilestone = distanceKm
      promptAction.showToast({ message: `已完成 ${distanceKm} 公里！` })
    } else if (timeMin > 0 && timeMin % 10 === 0 && this.elapsedSeconds % 60 === 0) {
      promptAction.showToast({ message: `已运动 ${timeMin} 分钟！` })
    }
    
    // 检查目标达成
    if (this.targetType === 'time' && this.elapsedSeconds >= this.targetValue * 60) {
      promptAction.showToast({ message: '🎉 目标达成！' })
    } else if (this.targetType === 'distance' && this.distance >= this.targetValue) {
      promptAction.showToast({ message: '🎉 目标达成！' })
    } else if (this.targetType === 'calories' && this.calories >= this.targetValue) {
      promptAction.showToast({ message: '🎉 目标达成！' })
    }
  }
  
  private getHeartRateZone(): string {
    const maxHR = this.getMaxHeartRate()
    const percentage = (this.currentHeartRate / maxHR) * 100
    
    if (percentage < 50) return '休息'
    if (percentage < 65) return '燃脂'
    if (percentage < 75) return '有氧'
    if (percentage < 85) return '无氧'
    return '极限'
  }
  
  private getHeartRateZoneColor(): string {
    const zone = this.getHeartRateZone()
    if (zone === '休息') return '#9E9E9E'
    if (zone === '燃脂') return '#2196F3'
    if (zone === '有氧') return '#4CAF50'
    if (zone === '无氧') return '#FF9800'
    return '#F44336'
  }
  
  private getHeartRatePosition(): number {
    const maxHR = this.getMaxHeartRate()
    const percentage = (this.currentHeartRate / maxHR) * 100
    return Math.min(95, Math.max(0, percentage))
  }
  
  private getMaxHeartRate(): number {
    return 220 - 25 // 假设年龄25岁
  }
  
  private getScoreColor(): string {
    if (this.postureScore >= 90) return '#4CAF50'
    if (this.postureScore >= 75) return '#8BC34A'
    if (this.postureScore >= 60) return '#FF9800'
    return '#F44336'
  }
  
  private getScoreDescription(): string {
    if (this.postureScore >= 90) return '优秀！姿态标准，保持下去'
    if (this.postureScore >= 75) return '良好，还有提升空间'
    if (this.postureScore >= 60) return '一般，注意姿态调整'
    return '需要改进，请关注建议'
  }
  
  private initMetricsByType(): void {
    if (this.selectedType === '跑步') {
      this.currentPace = '6:00'
      this.currentCadence = 165
      this.currentHeartRate = 130
    } else if (this.selectedType === '骑行') {
      this.currentPace = '25'
      this.currentCadence = 85
      this.currentHeartRate = 125
    } else if (this.selectedType === '游泳') {
      this.currentPace = '2:10'
      this.currentCadence = 38
      this.currentHeartRate = 120
    }
  }
  
  private updateMetrics(): void {
    const hrChange = Math.floor(Math.random()*11-5)
    
    if (this.selectedType === '跑步') {
      const cadenceChange = Math.floor(Math.random()*9-4)
      const paceChange = Math.floor(Math.random()*13-6)
      
      this.currentHeartRate = Math.max(90, Math.min(185, this.currentHeartRate + hrChange))
      this.currentCadence = Math.max(140, Math.min(190, this.currentCadence + cadenceChange))
      
      const currentPaceSec = this.parsePaceToSeconds(this.currentPace)
      const newPaceSec = Math.max(240, Math.min(480, currentPaceSec + paceChange))
      const minutes = Math.floor(newPaceSec/60)
      const seconds = newPaceSec%60
      this.currentPace = `${minutes}:${seconds.toString().padStart(2,'0')}`
      
    } else if (this.selectedType === '骑行') {
      const cadenceChange = Math.floor(Math.random()*7-3)
      const speedChange = Math.floor(Math.random()*5-2)
      
      this.currentHeartRate = Math.max(90, Math.min(175, this.currentHeartRate + hrChange))
      this.currentCadence = Math.max(60, Math.min(110, this.currentCadence + cadenceChange))
      
      const currentSpeed = parseInt(this.currentPace)
      const newSpeed = Math.max(15, Math.min(35, currentSpeed + speedChange))
      this.currentPace = `${newSpeed}`
      
    } else if (this.selectedType === '游泳') {
      const cadenceChange = Math.floor(Math.random()*5-2)
      const paceChange = Math.floor(Math.random()*7-3)
      
      this.currentHeartRate = Math.max(85, Math.min(170, this.currentHeartRate + hrChange))
      this.currentCadence = Math.max(25, Math.min(50, this.currentCadence + cadenceChange))
      
      const currentPaceSec = this.parsePaceToSeconds(this.currentPace)
      const newPaceSec = Math.max(90, Math.min(180, currentPaceSec + paceChange))
      const minutes = Math.floor(newPaceSec/60)
      const seconds = newPaceSec%60
      this.currentPace = `${minutes}:${seconds.toString().padStart(2,'0')}`
    }
    
    this.refreshKey++
    
    // 更新姿态评分（随机小幅波动）
    const scoreChange = Math.floor(Math.random() * 7 - 3) // -3 到 +3
    this.postureScore = Math.max(60, Math.min(98, this.postureScore + scoreChange))
    
    this.store.updateLiveMetrics({ heartRate: this.currentHeartRate, cadence: this.currentCadence, pace: this.currentPace })
  }
  
  private parsePaceToSeconds(pace: string): number {
    if (pace.includes(':')) {
      const parts = pace.split(':')
      return parseInt(parts[0]) * 60 + parseInt(parts[1])
    } else {
      return parseInt(pace)
    }
  }
  
  private updateAnalysis(): void {
    let analyses: string[] = []
    
    if (this.selectedType === '跑步') {
      analyses = [
        '当前步频165 spm配合心率130 bpm，处于有氧区间，适合长距离跑步训练',
        '步幅与心率数据显示，当前强度适中，建议保持此节奏完成有氧耐力训练',
        '心率稳定在130 bpm，步频匀速，呼吸节律良好，可适当延长训练时长',
        '步频偏快但心率正常，说明步幅较小，可尝试适当增大步幅提升效率',
        '心率上升至140 bpm，步频未变，提示疲劳累积，建议降低配速或休息',
        '步频与心率呈正相关，触地时间较短，跑步经济性良好',
        '呼吸频率与步频不协调，建议调整为3步一吸3步一呼的节奏',
        '当前心率区间适合燃脂，步态稳定，建议保持40分钟以上获得最佳效果'
      ]
    } else if (this.selectedType === '骑行') {
      analyses = [
        '踏频85 rpm心率125 bpm，处于有氧强度，适合长途骑行训练',
        '踏频稳定但心率波动，提示阻力变化频繁，注意保持匀速踩踏',
        '当前踏频与心率比值理想，功率输出效率高，可维持此强度',
        '心率上升但踏频下降，说明阻力过大，建议换低档位提高踏频',
        '踏频超过90 rpm心率平稳，踩踏技术良好，有氧能力强',
        '心率达到最大心率70%，踏频匀速，脂肪燃烧效率最佳',
        '踏频与呼吸频率协调性好，建议保持此节奏完成今日训练目标',
        '功率输出与心率数据显示，当前强度略低，可适当增加阻力'
      ]
    } else if (this.selectedType === '游泳') {
      analyses = [
        '划频38 spm心率120 bpm，水下姿态良好，能量消耗适中',
        '划频稳定但心率偏高，提示划水效率有待提升，注意延长划程',
        '当前心率区间适合有氧训练，划频匀速说明技术稳定性好',
        '划频与心率数据显示，当前配速可持续性强，适合长距离游泳',
        '心率稳定在有氧区间，划频较低，说明划水效率高，体能储备充足',
        '呼吸节律与划频配合良好，换气时心率波动小，技术娴熟',
        '划频增加但心率平稳，说明体能状态良好，可尝试冲刺训练',
        '当前配速下心率控制良好，建议保持此强度完成训练计划'
      ]
    }
    
    this.currentAnalysis = analyses[Math.floor(Math.random() * analyses.length)]
  }

  private updateSuggestion(): void {
    let suggestions: string[] = []
    
    if (this.selectedType === '跑步') {
      suggestions = [
        '摆臂幅度略小，建议加大前后摆幅',
        '落地过跟，尝试前脚掌过渡',
        '躯干前倾角度偏大，保持微微前倾即可',
        '步频偏低，提升到170-180更省力',
        '肩颈放松，避免聳肩',
        '呼吸节律不稳，试试2吸2呼',
        '膝盖内扣迹象，注意对齐',
        '步幅略大，缩短步幅提高步频',
        '核心收紧，保持躯干稳定',
        '手臂放松，自然摆动',
        '目视前方，保持头部稳定'
      ]
    } else if (this.selectedType === '骑行') {
      suggestions = [
        '上身过度前倾，适当调整坐姿',
        '踏频偏低，建议提升到80-90rpm',
        '握把姿势紧张，手腕保持放松',
        '膝盖轨迹偏离，注意对齐脚踏',
        '呼吸过浅，试试深呼吸',
        '脚掌位置不当，调整到前脚掌踩踏',
        '核心无力，收紧腹部保持稳定',
        '肩膀耸起，保持肩部放松',
        '踩踏力量不均，注意圆周发力',
        '坐垫高度可能不合适，建议调整'
      ]
    } else if (this.selectedType === '游泳') {
      suggestions = [
        '打腿幅度过大，保持小腿轻快打水',
        '手臂入水角度偏大，注意前伸入水',
        '换气时头抬太高，侧转换气更省力',
        '划频偏慢，提升到35-45spm',
        '身体姿态下沉，收紧核心保持流线型',
        '划水路线偏短，延长划程提高效率',
        '呼吸节奏不稳，试试三划一换气',
        '手掌张太开，并拢手指增加划水面积',
        '转肩不充分，增加身体转动幅度',
        '抱水动作不明显，加强前伸抓水'
      ]
    }
    
    const tip = suggestions[Math.floor(Math.random() * suggestions.length)]
    this.store.pushSuggestion(tip)
    this.suggestions = [tip, ...this.suggestions]
    if (this.suggestions.length > 20) {
      this.suggestions = this.suggestions.slice(0, 20)
    }
  }

  private stop(): void {
    this.running = false
    this.paused = false
    this.locked = false
    
    // 清理所有定时器
    if (this.clockTimer !== undefined) {
      clearInterval(this.clockTimer)
      this.clockTimer = undefined
    }
    if (this.metricsTimer !== undefined) {
      clearInterval(this.metricsTimer)
      this.metricsTimer = undefined
    }
    if (this.suggestionTimer !== undefined) {
      clearInterval(this.suggestionTimer)
      this.suggestionTimer = undefined
    }
    if (this.analysisTimer !== undefined) {
      clearInterval(this.analysisTimer)
      this.analysisTimer = undefined
    }
    if (this.suggestionRotateTimer !== undefined) {
      clearInterval(this.suggestionRotateTimer)
      this.suggestionRotateTimer = undefined
    }
    
    // 显示运动总结
    const summary = `运动时长: ${this.formatTime(this.elapsedSeconds)}\n距离: ${this.distance.toFixed(2)} 公里\n卡路里: ${Math.floor(this.calories)} 千卡\n姿态评分: ${this.postureScore}/100`
    promptAction.showToast({ 
      message: '运动已结束\n' + summary,
      duration: 3000
    })
    
    this.store.endSession()
    
    // 重置状态
    this.currentPace = '0:00'
    this.currentCadence = 0
    this.currentHeartRate = 0
    this.suggestions = []
    this.currentAnalysis = ''
    this.refreshKey = 0
    this.elapsedSeconds = 0
    this.distance = 0
    this.calories = 0
    this.postureScore = 85
    this.currentSuggestionIndex = 0
  }
  
  aboutToDisappear(): void {
    this.stop()
  }
}
