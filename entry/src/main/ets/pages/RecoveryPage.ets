import { RecoveryCard } from '../model/Recovery'

@Entry
@Component
export struct RecoveryPage {
  private recoveryData: RecoveryCard[] = [
    { title: '训练负荷', value: '中等', detail: '今日训练负荷在可控范围，建议继续保持拉伸。' } as RecoveryCard,
    { title: '疲劳指数', value: '略高', detail: '检测到步频波动增大，注意补充睡眠与碳水。' } as RecoveryCard,
    { title: '恢复建议', value: '轻松慢跑 + 拉伸', detail: '10分钟轻松跑 + 5分钟臀部、腘绳肌拉伸。' } as RecoveryCard
  ]

  build() {
    Scroll() {
      Column() {
        Text('训练负荷与恢复评估')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16, top: 16 })

        ForEach(this.recoveryData, (item: RecoveryCard, index: number) => {
          Column() {
            Row() {
              Text(item.title)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
              Text(item.value)
                .fontSize(14)
                .fontColor('#FF6B35')
                .margin({ left: 8 })
            }
            .justifyContent(FlexAlign.SpaceBetween)
            Text(item.detail)
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 6 })
          }
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 })
        }, (item: RecoveryCard) => item.title)

        Button('生成恢复提醒')
          .width('calc(100% - 32vp)')
          .height(48)
          .margin({ left: 16, right: 16, top: 24 })
          .backgroundColor('#FF6B35')
          .fontColor(Color.White)
          .borderRadius(24)
          .onClick(() => AlertDialog.show({ title: '提醒已设置', message: '后续将基于Mock数据推送通知。' }))
      }
    }
    .scrollBar(BarState.Off)
    .backgroundColor('#F5F5F5')
    .width('100%')
    .height('100%')
  }
}
