import { PredictionStore } from '../store/PredictionStore'
import type { PredictionItem } from '../model/Workout'

@Entry
@Component
export struct PredictionPage {
  private store: PredictionStore = PredictionStore.getInstance()

  aboutToAppear() {
    if (this.store.predictions.length === 0) {
      this.store.loadMock()
    }
  }

  build() {
    Scroll() {
      Column() {
        Text('健康与运动趋势预测')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16, top: 16 })

        Text(`最近更新：${this.formatTime(this.store.lastUpdated)}`)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ left: 16, top: 4 })

        ForEach(this.store.predictions, (item: PredictionItem, index: number) => {
          Column() {
            Row() {
              Column() {
                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Text(item.description)
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ top: 6 })
              }
              Row() {
                Text(`${Math.round(item.confidence * 100)}%`)
                  .fontSize(16)
                  .fontColor('#FF6B35')
                Text('置信度')
                  .fontSize(10)
                  .fontColor('#999999')
                  .margin({ left: 4 })
              }
            }
          }
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 })
        }, (item: PredictionItem, index: number) => item.title)

        Button('刷新预测')
          .width('calc(100% - 32vp)')
          .height(48)
          .margin({ left: 16, right: 16, top: 24 })
          .backgroundColor('#FF6B35')
          .fontColor(Color.White)
          .borderRadius(24)
          .onClick(() => {
            this.store.loadMock()
            AlertDialog.show({ title: '预测更新', message: 'Mock数据已刷新。' })
          })
      }
    }
    .scrollBar(BarState.Off)
    .backgroundColor('#F5F5F5')
    .width('100%')
    .height('100%')
  }

  private formatTime(timestamp: number): string {
    if (!timestamp) {
      return '未刷新'
    }
    const date = new Date(timestamp)
    return `${date.getMonth()+1}/${date.getDate()} ${date.getHours()}:${date.getMinutes().toString().padStart(2,'0')}`
  }
}
