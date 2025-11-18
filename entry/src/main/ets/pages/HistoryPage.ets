import { WorkoutStore, type WorkoutSession } from '../store/WorkoutStore'

@Entry
@Component
export struct HistoryPage {
  private store: WorkoutStore = WorkoutStore.getInstance()

  aboutToAppear() {
    this.store.loadFromStorage()
  }

  build() {
    Scroll() {
      Column() {
        Text('历史记录').fontSize(20).fontWeight(FontWeight.Bold).margin({ left: 16, top: 16 })
        ForEach(this.store.sessions, (session: WorkoutSession, index: number) => {
          Column() {
            Text(`${session.type} · ${Math.floor(session.duration/60)}分钟 · 正确动作${session.correctCount || 0} / 错误动作${session.incorrectCount || 0}`)
              .fontSize(14).fontColor('#333333')
            Text(`${new Date(session.startAt).toLocaleString()} - ${new Date(session.endAt||session.startAt).toLocaleString()}`)
              .fontSize(12).fontColor('#888888').margin({ top: 4 })
            if (session.suggestions && session.suggestions.length>0) {
              Text('建议：' + session.suggestions.slice(0,3).join('；'))
                .fontSize(12).fontColor('#666666').margin({ top: 6 })
            }
          }
          .backgroundColor(Color.White).borderRadius(12).padding(16)
          .margin({ left: 16, right: 16, top: 12 })
        }, (session: WorkoutSession, index: number) => session.id.toString())
      }
    }
    .scrollBar(BarState.Off)
    .width('100%').height('100%')
    .backgroundColor('#F5F5F5')
  }
}
