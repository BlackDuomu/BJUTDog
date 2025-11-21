import { DeviceStore, type DeviceInfo } from '../store/DeviceStore'
import router from '@ohos.router'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct DeviceManagePage {
  private store: DeviceStore = DeviceStore.getInstance()
  @State devices: DeviceInfo[] = []
  @State refreshKey: number = 0

  aboutToAppear() {
    this.store.ensureMockDevices()
    this.devices = [...this.store.devices]
  }

  onPageShow() {
    this.devices = [...this.store.devices]
    this.refreshKey++
  }

  private handleConnect(id: string): void {
    this.store.connect(id)
    this.devices = [...this.store.devices]
    this.refreshKey++
  }

  private handleDisconnect(id: string): void {
    this.store.disconnect(id)
    this.devices = [...this.store.devices]
    this.refreshKey++
  }

  private handleScan(): void {
    this.store.scanMock()
    this.devices = [...this.store.devices]
    this.refreshKey++
  }

  private handleSync(deviceId: string): void {
    this.store.syncDeviceData(deviceId)
    this.devices = [...this.store.devices]
    this.refreshKey++
    promptAction.showToast({ message: '同步成功' })
  }

  private navigateToDetail(deviceId: string): void {
    router.pushUrl({
      url: 'pages/DeviceDetailPage',
      params: { deviceId }
    })
  }

  private getTimeSince(timestamp: number | undefined): string {
    if (!timestamp) return '未同步'
    const now = Date.now()
    const diff = now - timestamp
    const seconds = Math.floor(diff / 1000)
    const minutes = Math.floor(seconds / 60)
    const hours = Math.floor(minutes / 60)
    const days = Math.floor(hours / 24)
    
    if (days > 0) return `${days}天前`
    if (hours > 0) return `${hours}小时前`
    if (minutes > 0) return `${minutes}分钟前`
    return '刚刚'
  }

  build() {
    Scroll() {
      Column() {
        Text('设备管理').fontSize(20).fontWeight(FontWeight.Bold).margin({ left: 16, top: 16 })

        Button('扫描设备')
          .width('calc(100% - 32vp)').height(44).borderRadius(22)
          .backgroundColor('#FF6B35').fontColor(Color.White)
          .margin({ left: 16, right: 16, top: 12 })
          .onClick(()=> this.handleScan())

        ForEach(this.devices, (device: DeviceInfo)=> {
          Column() {
            Row() {
              Column() {
                Row() {
                  Text(device.name).fontSize(16).fontWeight(FontWeight.Medium)
                  Circle({ width: 8, height: 8 })
                    .fill(device.connected ? '#4CAF50' : '#999999')
                    .margin({ left: 8 })
                }

                Text(device.connected ? `已连接 · 电量${device.battery}%` : '未连接')
                  .fontSize(12).fontColor('#666666').margin({ top: 4 })
                
                if (device.connected && device.lastSyncTime) {
                  Text(`同步: ${this.getTimeSince(device.lastSyncTime)}`)
                    .fontSize(11).fontColor('#999999').margin({ top: 2 })
                }
              }
              .alignItems(HorizontalAlign.Start)
              .flexGrow(1)

              Column() {
                if (device.connected) {
                  Button('断开')
                    .height(32)
                    .fontSize(14)
                    .backgroundColor('#FF4D4F')
                    .onClick(()=> this.handleDisconnect(device.id))
                } else {
                  Button('连接')
                    .height(32)
                    .fontSize(14)
                    .backgroundColor('#4CAF50')
                    .onClick(()=> this.handleConnect(device.id))
                }
              }
            }
            .width('100%')

            if (device.connected) {
              Row() {
                Button('手动同步')
                  .fontSize(14)
                  .height(36)
                  .layoutWeight(1)
                  .backgroundColor('#FF6B35')
                  .onClick(() => this.handleSync(device.id))

                Button('设备详情')
                  .fontSize(14)
                  .height(36)
                  .layoutWeight(1)
                  .backgroundColor('#2196F3')
                  .margin({ left: 12 })
                  .onClick(() => this.navigateToDetail(device.id))
              }
              .width('100%')
              .margin({ top: 12 })
            } else {
              Button('查看详情')
                .fontSize(14)
                .height(36)
                .width('100%')
                .backgroundColor('#E0E0E0')
                .fontColor('#666666')
                .margin({ top: 12 })
                .onClick(() => this.navigateToDetail(device.id))
            }
          }
          .width('100%')
          .padding(16).backgroundColor(Color.White).borderRadius(12)
          .margin({ left: 16, right: 16, top: 12 })
          .key(`device_${device.id}_${this.refreshKey}`)
        }, (device: DeviceInfo, index: number) => `${device.id}_${this.refreshKey}`)
      }
    }
    .scrollBar(BarState.Off)
    .width('100%').height('100%')
    .backgroundColor('#F5F5F5')
  }
}
