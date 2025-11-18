import { WorkoutStore, type WorkoutSession } from '../store/WorkoutStore'
import { PostureEngineMock } from '../common/PostureEngineMock'

@Entry
@Component
export struct WorkoutSessionPage {
  private store: WorkoutStore = WorkoutStore.getInstance()
  @State running: boolean = false
  @State useCamera: boolean = true
  @State useWatch: boolean = false
  @State selectedType: string = '跑步'
  private timer?: number

  build() {
    Column() {
      // 运动类型与设备选择
      this.SessionHeader()
      if (this.running) {
        this.LiveMetrics()
        this.Suggestions()
        Button('结束运动')
          .width('calc(100% - 32vp)').height(48).borderRadius(24)
          .backgroundColor('#FF4D4F').fontColor(Color.White)
          .margin({ top: 16, left: 16, right: 16, bottom: 16 })
          .onClick(() => this.stop())
      } else {
        Button('开始运动')
          .width('calc(100% - 32vp)').height(48).borderRadius(24)
          .backgroundColor('#FF6B35').fontColor(Color.White)
          .margin({ top: 16, left: 16, right: 16, bottom: 16 })
          .onClick(() => this.start())
      }
    }
    .width('100%').height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder SessionHeader() {
    Column() {
      Text('选择运动与设备').fontSize(18).fontWeight(FontWeight.Bold).margin({ top: 16, left: 16 })
      Row() {
        this.WorkoutTypeRadio('跑步')
        this.WorkoutTypeRadio('骑行')
        this.WorkoutTypeRadio('游泳')
      }
      .margin({ left: 16, top: 8 })

      Row() {
        this.DeviceCheckbox('camera', '使用摄像头', this.useCamera, (checked: boolean) => this.useCamera = checked)
        this.DeviceCheckbox('watch', '连接手表', this.useWatch, (checked: boolean) => this.useWatch = checked)
      }.margin({ left: 16, top: 12 })

      if (!this.useCamera && !this.useWatch) {
        Text('请至少选择一个：摄像头 或 手表').fontSize(12).fontColor('#FF4D4F').margin({ left:16, top: 8 })
      }
    }
    .backgroundColor(Color.White).borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
    .padding(16)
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
        this.Metric('配速', this.store.liveMetrics.pace)
        this.Metric('步频', `${this.store.liveMetrics.cadence} spm`)
        this.Metric('心率', `${this.store.liveMetrics.heartRate} bpm`)
      }.margin({ top: 12 })
    }
    .backgroundColor(Color.White).borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder Suggestions() {
    Column() {
      Text('姿态建议').fontSize(18).fontWeight(FontWeight.Bold)
      ForEach(this.store.suggestions, (suggestion: string, index: number) => {
        Text(`· ${suggestion}`)
          .fontSize(14).fontColor('#333333').margin({ top: 6 })
      }, (suggestion: string, index: number) => `${suggestion}-${index}`)
    }
    .backgroundColor(Color.White).borderRadius(12)
    .padding(16)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder Metric(label: string, value: string) {
    Column() {
      Text(label).fontSize(12).fontColor('#666666')
      Text(value).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#333333').margin({ top: 6 })
    }.width('32%')
  }

  private start(): void {
    if (!this.useCamera && !this.useWatch) {
      return
    }
    this.store.beginSession(this.selectedType)
    this.running = true
    // 启动mock引擎
    PostureEngineMock.start((metricUpdate)=> {
      this.store.updateLiveMetrics(metricUpdate)
    }, (suggestion)=> {
      this.store.pushSuggestion(suggestion)
    })
  }

  private stop(): void {
    this.running = false
    PostureEngineMock.stop()
    this.store.endSession()
  }
}
