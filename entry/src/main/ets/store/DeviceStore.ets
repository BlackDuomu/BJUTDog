export interface DeviceInfo {
  id: string
  name: string
  connected: boolean
  battery: number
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

  ensureMockDevices(): void {
    if (this.devices.length === 0) {
      this.devices = [
        { id: 'dev-001', name: '校园手表 A1', connected: false, battery: 0 },
        { id: 'dev-002', name: '校园手环 B3', connected: false, battery: 0 }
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
    this.devices = this.devices.map((device: DeviceInfo): DeviceInfo => {
      if (device.id !== id) {
        return device
      }
      const updated: DeviceInfo = {
        id: device.id,
        name: device.name,
        connected: true,
        battery: device.battery || Math.floor(Math.random()*40)+60
      }
      return updated
    })
  }

  disconnect(id: string): void {
    this.devices = this.devices.map((device: DeviceInfo): DeviceInfo => {
      if (device.id !== id) {
        return device
      }
      const updated: DeviceInfo = {
        id: device.id,
        name: device.name,
        connected: false,
        battery: device.battery
      }
      return updated
    })
  }
}
