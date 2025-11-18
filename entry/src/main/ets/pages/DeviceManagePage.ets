import { DeviceStore, type DeviceInfo } from '../store/DeviceStore'

@Entry
@Component
export struct DeviceManagePage {
  private store: DeviceStore = DeviceStore.getInstance()

  aboutToAppear() {
    this.store.ensureMockDevices()
  }

  build() {
    Scroll() {
      Column() {
        Text('设备管理').fontSize(20).fontWeight(FontWeight.Bold).margin({ left: 16, top: 16 })

        Button('扫描设备')
          .width('calc(100% - 32vp)').height(44).borderRadius(22)
          .backgroundColor('#FF6B35').fontColor(Color.White)
          .margin({ left: 16, right: 16, top: 12 })
          .onClick(()=> this.store.scanMock())

        ForEach(this.store.devices, (device: DeviceInfo)=> {
          Row() {
            Column() {
              Text(device.name).fontSize(16).fontWeight(FontWeight.Medium)
              Text(device.connected ? `已连接 · 电量${device.battery}%` : '未连接')
                .fontSize(12).fontColor('#666666').margin({ top: 4 })
            }
            .width('65%')

            Row() {
              if (device.connected) {
                Button('断开')
                  .height(32)
                  .onClick(()=> this.store.disconnect(device.id))
              } else {
                Button('连接')
                  .height(32)
                  .onClick(()=> this.store.connect(device.id))
              }
            }
            .justifyContent(FlexAlign.End)
            .width('35%')
          }
          .padding(16).backgroundColor(Color.White).borderRadius(12)
          .margin({ left: 16, right: 16, top: 12 })
        }, (device: DeviceInfo, index: number) => device.id)
      }
    }
    .scrollBar(BarState.Off)
    .width('100%').height('100%')
    .backgroundColor('#F5F5F5')
  }
}
