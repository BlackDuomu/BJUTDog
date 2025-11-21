import router from '@ohos.router'
import { DeviceStore, DeviceInfo } from '../store/DeviceStore'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct DeviceDetailPage {
  private store: DeviceStore = DeviceStore.getInstance()
  @State deviceInfo: DeviceInfo | null = null
  @State refreshKey: number = 0

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    if (params && params['deviceId']) {
      this.loadDeviceInfo(params['deviceId'])
    }
  }

  private loadDeviceInfo(deviceId: string): void {
    const device = this.store.devices.find(d => d.id === deviceId)
    if (device) {
      this.deviceInfo = device
    }
  }

  private formatTime(timestamp: number | undefined): string {
    if (!timestamp) return '未知'
    const date = new Date(timestamp)
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')} ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`
  }

  private getTimeSince(timestamp: number | undefined): string {
    if (!timestamp) return '未知'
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

  private handleSync(): void {
    if (this.deviceInfo && this.deviceInfo.connected) {
      this.store.syncDeviceData(this.deviceInfo.id)
      this.loadDeviceInfo(this.deviceInfo.id)
      this.refreshKey++
      promptAction.showToast({ message: '同步成功' })
    } else {
      promptAction.showToast({ message: '请先连接设备' })
    }
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back'))
          .width(24).height(24).margin({ right: 12 })
          .onClick(() => router.back())
        Text('设备详情').fontSize(20).fontWeight(FontWeight.Bold).flexGrow(1)
      }
      .width('100%').padding(16)
      .backgroundColor(Color.White)

      if (this.deviceInfo) {
        Scroll() {
          Column() {
            this.DeviceBasicInfo()
            this.DeviceDetailInfo()
            this.DeviceStatistics()
            this.SyncSection()
          }
          .width('100%')
        }
        .scrollBar(BarState.Off)
      } else {
        Column() {
          Text('设备信息不存在').fontSize(16).fontColor('#999999')
        }
        .width('100%').height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%').height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder DeviceBasicInfo() {
    Column() {
      Row() {
        Text(this.deviceInfo?.name || '未知设备')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .flexGrow(1)

        Row() {
          Circle({ width: 8, height: 8 })
            .fill(this.deviceInfo?.connected ? '#4CAF50' : '#999999')
          Text(this.deviceInfo?.connected ? '已连接' : '未连接')
            .fontSize(14)
            .fontColor(this.deviceInfo?.connected ? '#4CAF50' : '#999999')
            .margin({ left: 6 })
        }
      }
      .width('100%')

      Row() {
        Text(`电量 ${this.deviceInfo?.battery || 0}%`)
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .width('calc(100% - 32vp)')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder DeviceDetailInfo() {
    Column() {
      Text('设备信息').fontSize(18).fontWeight(FontWeight.Bold).margin({ bottom: 16 })

      this.InfoRow('型号', this.deviceInfo?.modelNumber || '未知')
      this.InfoRow('序列号', this.deviceInfo?.serialNumber || '未知')
      this.InfoRow('固件版本', this.deviceInfo?.firmwareVersion || '未知')
      this.InfoRow('首次配对', this.formatTime(this.deviceInfo?.firstPairedTime))
      this.InfoRow('使用天数', `${this.deviceInfo?.usageDays || 0} 天`)
    }
    .width('calc(100% - 32vp)')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder DeviceStatistics() {
    Column() {
      Text('累计统计').fontSize(18).fontWeight(FontWeight.Bold).margin({ bottom: 16 })

      GridRow({ columns: 2, gutter: 16 }) {
        GridCol() {
          this.StatCard('累计步数', `${this.deviceInfo?.totalSteps || 0}`, '步', '#FF6B35')
        }
        GridCol() {
          this.StatCard('累计时长', `${this.deviceInfo?.totalMinutes || 0}`, '分钟', '#4CAF50')
        }
        GridCol() {
          this.StatCard('日均步数', `${Math.round((this.deviceInfo?.totalSteps || 0) / (this.deviceInfo?.usageDays || 1))}`, '步', '#2196F3')
        }
        GridCol() {
          this.StatCard('日均时长', `${Math.round((this.deviceInfo?.totalMinutes || 0) / (this.deviceInfo?.usageDays || 1))}`, '分钟', '#9C27B0')
        }
      }
    }
    .width('calc(100% - 32vp)')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16 })
  }

  @Builder SyncSection() {
    Column() {
      Text('数据同步').fontSize(18).fontWeight(FontWeight.Bold).margin({ bottom: 16 })

      Row() {
        Column() {
          Text('最后同步时间').fontSize(14).fontColor('#666666')
          Text(this.getTimeSince(this.deviceInfo?.lastSyncTime)).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#333333').margin({ top: 4 })
          Text(this.formatTime(this.deviceInfo?.lastSyncTime)).fontSize(12).fontColor('#999999').margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .flexGrow(1)

        Button('手动同步')
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#FF6B35')
          .borderRadius(20)
          .height(40)
          .width(100)
          .onClick(() => this.handleSync())
      }
      .width('100%')
      .key(`sync_section_${this.refreshKey}`)
    }
    .width('calc(100% - 32vp)')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 16, bottom: 16 })
  }

  @Builder InfoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .width(80)

      Text(value)
        .fontSize(14)
        .fontColor('#333333')
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .border({ width: { bottom: 1 }, color: '#F0F0F0', style: BorderStyle.Solid })
  }

  @Builder StatCard(label: string, value: string, unit: string, color: string) {
    Column() {
      Text(label).fontSize(12).fontColor('#666666')
      Row() {
        Text(value).fontSize(24).fontWeight(FontWeight.Bold).fontColor(color)
        Text(unit).fontSize(12).fontColor('#999999').margin({ left: 4, bottom: 4 }).alignSelf(ItemAlign.End)
      }
      .margin({ top: 8 })
    }
    .width('100%')
    .height(100)
    .padding(16)
    .backgroundColor('#F8F9FA')
    .borderRadius(8)
    .alignItems(HorizontalAlign.Start)
  }
}

