export interface DeviceStatus {
  id: string
  name: string
  connected: boolean
  battery: number
  lastSyncTime?: string
  sensorType?: string
  firmwareVersion?: string
}

export interface DeviceEventLog {
  id: string
  message: string
  level: 'info' | 'warn'
  timestamp: number
}

