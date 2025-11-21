import { WorkoutStore, type DeviceDataSync } from './WorkoutStore'

export interface DeviceInfo {
  id: string
  name: string
  connected: boolean
  battery: number
  todaySteps?: number
  todayMinutes?: number
  avgHeartRate?: number
  restingHeartRate?: number
  lastSyncTime?: number        // 最后同步时间
  modelNumber?: string         // 型号
  serialNumber?: string        // 序列号
  firmwareVersion?: string     // 固件版本
  totalSteps?: number          // 累计步数
  totalMinutes?: number        // 累计运动时长
  usageDays?: number           // 使用天数
  firstPairedTime?: number     // 首次配对时间
}

export class DeviceStore {
  private static instance: DeviceStore
  static getInstance(): DeviceStore {
    if (!DeviceStore.instance) {
      DeviceStore.instance = new DeviceStore()
    }
    return DeviceStore.instance
  }

  devices: DeviceInfo[] = []
  private workoutStore: WorkoutStore = WorkoutStore.getInstance()

  ensureMockDevices(): void {
    if (this.devices.length === 0) {
      const now = Date.now()
      const thirtyDaysAgo = now - 30 * 24 * 60 * 60 * 1000
      const sixtyDaysAgo = now - 60 * 24 * 60 * 60 * 1000
      
      this.devices = [
        {
          id: 'dev-001',
          name: '校园手表 A1',
          connected: false,
          battery: 0,
          todaySteps: 9999,
          todayMinutes: 85,
          avgHeartRate: 128,
          restingHeartRate: 62,
          modelNumber: 'A1-2024',
          serialNumber: 'SN20240001',
          firmwareVersion: 'v2.3.1',
          totalSteps: 285000,
          totalMinutes: 2850,
          usageDays: 30,
          firstPairedTime: thirtyDaysAgo
        },
        {
          id: 'dev-002',
          name: '校园手表 B3',
          connected: false,
          battery: 0,
          todaySteps: 12580,
          todayMinutes: 120,
          avgHeartRate: 135,
          restingHeartRate: 58,
          modelNumber: 'B3-2024',
          serialNumber: 'SN20240002',
          firmwareVersion: 'v3.1.0',
          totalSteps: 560000,
          totalMinutes: 5200,
          usageDays: 60,
          firstPairedTime: sixtyDaysAgo
        }
      ]
    }
  }

  scanMock(): void {
    for (const d of this.devices) {
      if (!d.connected) {
        d.battery = Math.floor(Math.random()*60) + 20
      }
    }
  }

  connect(id: string): void {
    const targetDevice = this.devices.find(d => d.id === id)
    if (!targetDevice) {
      console.log('设备未找到:', id)
      return
    }
    
    const connectedDevices = this.devices.filter(d => d.connected && d.id !== id)
    
    this.devices = this.devices.map((device: DeviceInfo): DeviceInfo => {
      if (device.id === id) {
        console.log(`连接设备 ${device.name}`)
        const connected: DeviceInfo = {
          id: device.id,
          name: device.name,
          connected: true,
          battery: device.battery || Math.floor(Math.random()*40)+60,
          todaySteps: device.todaySteps,
          todayMinutes: device.todayMinutes,
          avgHeartRate: device.avgHeartRate,
          restingHeartRate: device.restingHeartRate,
          lastSyncTime: Date.now(),
          modelNumber: device.modelNumber,
          serialNumber: device.serialNumber,
          firmwareVersion: device.firmwareVersion,
          totalSteps: device.totalSteps,
          totalMinutes: device.totalMinutes,
          usageDays: device.usageDays,
          firstPairedTime: device.firstPairedTime
        }
        return connected
      } else if (device.connected) {
        console.log(`自动断开设备 ${device.name}`)
        this.workoutStore.removeSyncedDevice(device.id, true)
        const disconnected: DeviceInfo = {
          id: device.id,
          name: device.name,
          connected: false,
          battery: device.battery,
          todaySteps: device.todaySteps,
          todayMinutes: device.todayMinutes,
          avgHeartRate: device.avgHeartRate,
          restingHeartRate: device.restingHeartRate,
          lastSyncTime: device.lastSyncTime,
          modelNumber: device.modelNumber,
          serialNumber: device.serialNumber,
          firmwareVersion: device.firmwareVersion,
          totalSteps: device.totalSteps,
          totalMinutes: device.totalMinutes,
          usageDays: device.usageDays,
          firstPairedTime: device.firstPairedTime
        }
        return disconnected
      }
      return device
    })
    
    if (targetDevice.todaySteps !== undefined && targetDevice.todayMinutes !== undefined) {
      const syncData: DeviceDataSync = {
        steps: targetDevice.todaySteps,
        minutes: targetDevice.todayMinutes,
        avgHeartRate: targetDevice.avgHeartRate,
        restingHeartRate: targetDevice.restingHeartRate
      }
      console.log(`[DeviceStore] 准备同步设备 ${targetDevice.name} (${targetDevice.id}) 数据:`, JSON.stringify(syncData))
      this.workoutStore.syncDeviceData(targetDevice.id, syncData)
      console.log(`[DeviceStore] 同步完成，AppStorage验证 - steps:`, AppStorage.Get('workout_today_steps'), 'minutes:', AppStorage.Get('workout_today_minutes'))
    } else {
      console.log(`[DeviceStore] 警告：设备 ${targetDevice.name} 没有步数或时长数据`)
    }
  }
  
  syncDeviceData(deviceId: string): void {
    const device = this.devices.find(d => d.id === deviceId)
    if (device && device.connected && device.todaySteps !== undefined && device.todayMinutes !== undefined) {
      const syncData: DeviceDataSync = {
        steps: device.todaySteps,
        minutes: device.todayMinutes,
        avgHeartRate: device.avgHeartRate,
        restingHeartRate: device.restingHeartRate
      }
      this.workoutStore.syncDeviceData(device.id, syncData)
      device.lastSyncTime = Date.now()
      console.log(`[DeviceStore] 手动同步设备 ${device.name} 完成`)
    }
  }

  disconnect(id: string): void {
    const device = this.devices.find(d => d.id === id)
    if (device) {
      this.workoutStore.removeSyncedDevice(id)
      console.log(`已断开设备 ${device.name}`)
    }
    
    this.devices = this.devices.map((device: DeviceInfo): DeviceInfo => {
      if (device.id !== id) {
        return device
      }
      const updated: DeviceInfo = {
        id: device.id,
        name: device.name,
        connected: false,
        battery: device.battery,
        todaySteps: device.todaySteps,
        todayMinutes: device.todayMinutes,
        avgHeartRate: device.avgHeartRate,
        restingHeartRate: device.restingHeartRate,
        lastSyncTime: device.lastSyncTime,
        modelNumber: device.modelNumber,
        serialNumber: device.serialNumber,
        firmwareVersion: device.firmwareVersion,
        totalSteps: device.totalSteps,
        totalMinutes: device.totalMinutes,
        usageDays: device.usageDays,
        firstPairedTime: device.firstPairedTime
      }
      return updated
    })
  }
}
