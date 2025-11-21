import { WorkoutSummary } from '../model/Workout'

export interface WorkoutSession {
  id: number
  type: string
  startAt: number
  endAt?: number
  duration: number // seconds
  steps?: number
  distance?: number
  avgHeartRate?: number
  correctCount?: number
  incorrectCount?: number
  suggestions: string[]
  calories?: number
  pace?: string
}

export interface LiveMetrics {
  pace: string
  cadence: number
  heartRate: number
}

export interface DeviceDataSync {
  steps: number
  minutes: number
  avgHeartRate?: number
  restingHeartRate?: number
}

export class WorkoutStore {
  private static instance: WorkoutStore
  static getInstance(): WorkoutStore {
    if (!WorkoutStore.instance) {
      WorkoutStore.instance = new WorkoutStore()
      if (AppStorage.Get('workout_today_steps') === undefined) {
        AppStorage.SetOrCreate('workout_today_steps', 0)
        AppStorage.SetOrCreate('workout_today_minutes', 0)
        AppStorage.SetOrCreate('workout_correct_rate', 83)
        AppStorage.SetOrCreate('workout_training_load', 150)
        AppStorage.SetOrCreate('workout_avg_heart_rate', 75)
        AppStorage.SetOrCreate('workout_resting_heart_rate', 58)
        AppStorage.SetOrCreate('workout_reminder_text', '开始今日运动，向目标前进！')
        AppStorage.SetOrCreate('workout_dashboard_refresh', 0)
      }
    }
    return WorkoutStore.instance
  }

  sessions: WorkoutSession[] = []
  recentSessions: WorkoutSession[] = []
  todaySteps: number = 0
  todayDuration: number = 0 // minutes
  goalProgress: number = 0
  todayCorrect: number = 100
  todayIncorrect: number = 20
  correctRate: number = 83
  restingHeartRate: number = 58
  avgHeartRate: number = 75
  trainingLoad: number = 150
  reminderText: string = '开始今日运动，向目标前进！'
  latestInsight: string = '动作稳定，可尝试提升节奏'
  private useDeviceData: boolean = false
  private syncedDevices: Map<string, DeviceDataSync> = new Map()

  // live
  liveMetrics: LiveMetrics = { pace: '0:00', cadence: 0, heartRate: 0 }
  suggestions: string[] = []
  private current?: WorkoutSession

  loadFromStorage(): void {
    console.log('[WorkoutStore] loadFromStorage 开始, useDeviceData=', this.useDeviceData)
    try {
      const raw = AppStorage.Get('workout_sessions') as string
      if (raw) {
        this.sessions = JSON.parse(raw) as WorkoutSession[]
        console.log('[WorkoutStore] 加载了', this.sessions.length, '个历史 session')
        this.computeStats()
      } else {
        console.log('[WorkoutStore] 没有历史 session，跳过 computeStats')
      }
    } catch {
      console.log('[WorkoutStore] 加载 session 出错')
    }
  }

  refreshStats(): void {
    this.computeStats()
  }

  private save(): void {
    AppStorage.SetOrCreate('workout_sessions', JSON.stringify(this.sessions))
  }

  beginSession(type: string): void {
    const s: WorkoutSession = { id: Date.now(), type, startAt: Date.now(), duration: 0, suggestions: [] }
    this.current = s
    this.suggestions = []
  }

  updateLiveMetrics(m: Partial<LiveMetrics>): void {
    this.liveMetrics = {
      pace: m.pace ?? this.liveMetrics.pace,
      cadence: m.cadence ?? this.liveMetrics.cadence,
      heartRate: m.heartRate ?? this.liveMetrics.heartRate
    }
  }

  pushSuggestion(s: string): void {
    this.suggestions.unshift(s)
    if (this.suggestions.length > 20) {
      this.suggestions.pop()
    }
  }

  endSession(): void {
    if (!this.current) {
      return
    }
    const end = Date.now()
    const durationSec = Math.max(1, Math.floor((end - this.current.startAt)/1000))
    const finished: WorkoutSession = {
      id: this.current.id,
      type: this.current.type,
      startAt: this.current.startAt,
      endAt: end,
      duration: durationSec,
      avgHeartRate: this.liveMetrics.heartRate,
      suggestions: this.suggestions.slice(),
      correctCount: Math.floor(Math.random()*20+10),
      incorrectCount: Math.floor(Math.random()*10)
    }
    this.sessions.unshift(finished)
    this.current = undefined
    this.save()
    this.computeStats()
  }

  getSummary(): WorkoutSummary {
    return {
      todaySteps: this.todaySteps,
      todayMinutes: this.todayDuration,
      todayCorrect: this.todayCorrect,
      todayIncorrect: this.todayIncorrect,
      correctRate: this.correctRate,
      restingHeartRate: this.restingHeartRate,
      avgHeartRate: this.avgHeartRate,
      trainingLoad: this.trainingLoad,
      reminderText: this.reminderText,
      latestInsight: this.latestInsight
    }
  }

  syncDeviceData(deviceId: string, deviceData: DeviceDataSync): void {
    console.log(`[WorkoutStore] syncDeviceData 被调用, deviceId=${deviceId}, steps=${deviceData.steps}, minutes=${deviceData.minutes}`)
    this.useDeviceData = true
    this.syncedDevices.set(deviceId, deviceData)
    
    let totalSteps = 0
    let totalMinutes = 0
    let totalHR = 0
    let totalRestingHR = 0
    let hrCount = 0
    let restingHRCount = 0
    
    for (const data of this.syncedDevices.values()) {
      totalSteps += data.steps
      totalMinutes += data.minutes
      if (data.avgHeartRate !== undefined) {
        totalHR += data.avgHeartRate
        hrCount++
      }
      if (data.restingHeartRate !== undefined) {
        totalRestingHR += data.restingHeartRate
        restingHRCount++
      }
    }
    
    console.log(`[WorkoutStore] 计算总数: totalSteps=${totalSteps}, totalMinutes=${totalMinutes}`)
    this.todaySteps = totalSteps
    this.todayDuration = totalMinutes
    if (hrCount > 0) {
      this.avgHeartRate = Math.round(totalHR / hrCount)
    }
    if (restingHRCount > 0) {
      this.restingHeartRate = Math.round(totalRestingHR / restingHRCount)
    }
    
    const stepTarget = (AppStorage.Get('goal_steps') as number) || 10000
    const minuteTarget = (AppStorage.Get('goal_minutes') as number) || 30
    const stepRate = Math.min(1, this.todaySteps/stepTarget)
    const minRate = Math.min(1, this.todayDuration/minuteTarget)
    this.goalProgress = Math.round(Math.min(1, (stepRate + minRate)/2) * 100) / 100
    
    this.trainingLoad = Math.min(500, Math.round((this.todayDuration * 6) + (this.avgHeartRate - 50)))
    this.reminderText = this.todayDuration < minuteTarget ? `今天还差 ${minuteTarget - this.todayDuration} 分钟运动` : '今日目标已完成，坚持不错'
    
    console.log(`[WorkoutStore] 准备更新 AppStorage: steps=${this.todaySteps}, minutes=${this.todayDuration}`)
    AppStorage.SetOrCreate('workout_today_steps', this.todaySteps)
    AppStorage.SetOrCreate('workout_today_minutes', this.todayDuration)
    AppStorage.SetOrCreate('workout_correct_rate', this.correctRate)
    AppStorage.SetOrCreate('workout_training_load', this.trainingLoad)
    AppStorage.SetOrCreate('workout_avg_heart_rate', this.avgHeartRate)
    AppStorage.SetOrCreate('workout_resting_heart_rate', this.restingHeartRate)
    AppStorage.SetOrCreate('workout_reminder_text', this.reminderText)
    
    console.log(`[WorkoutStore] 设备 ${deviceId} 数据已同步到 AppStorage 完成，已连接设备数: ${this.syncedDevices.size}`)
  }

  removeSyncedDevice(deviceId: string, skipUpdate: boolean = false): void {
    this.syncedDevices.delete(deviceId)
    
    if (this.syncedDevices.size === 0) {
      if (!skipUpdate) {
        this.useDeviceData = false
        this.todaySteps = 0
        this.todayDuration = 0
        this.avgHeartRate = 75
        this.restingHeartRate = 58
        this.goalProgress = 0
        this.trainingLoad = 150
        this.reminderText = '开始今日运动，向目标前进！'
        
        AppStorage.SetOrCreate('workout_today_steps', this.todaySteps)
        AppStorage.SetOrCreate('workout_today_minutes', this.todayDuration)
        AppStorage.SetOrCreate('workout_correct_rate', this.correctRate)
        AppStorage.SetOrCreate('workout_training_load', this.trainingLoad)
        AppStorage.SetOrCreate('workout_avg_heart_rate', this.avgHeartRate)
        AppStorage.SetOrCreate('workout_resting_heart_rate', this.restingHeartRate)
        AppStorage.SetOrCreate('workout_reminder_text', this.reminderText)
        
        console.log('所有设备已断开，恢复默认值')
      } else {
        console.log(`设备 ${deviceId} 已移除，等待新设备连接`)
      }
    } else {
      let totalSteps = 0
      let totalMinutes = 0
      let totalHR = 0
      let totalRestingHR = 0
      let hrCount = 0
      let restingHRCount = 0
      
      for (const data of this.syncedDevices.values()) {
        totalSteps += data.steps
        totalMinutes += data.minutes
        if (data.avgHeartRate !== undefined) {
          totalHR += data.avgHeartRate
          hrCount++
        }
        if (data.restingHeartRate !== undefined) {
          totalRestingHR += data.restingHeartRate
          restingHRCount++
        }
      }
      
      this.todaySteps = totalSteps
      this.todayDuration = totalMinutes
      if (hrCount > 0) {
        this.avgHeartRate = Math.round(totalHR / hrCount)
      }
      if (restingHRCount > 0) {
        this.restingHeartRate = Math.round(totalRestingHR / restingHRCount)
      }
      
      const stepTarget = (AppStorage.Get('goal_steps') as number) || 10000
      const minuteTarget = (AppStorage.Get('goal_minutes') as number) || 30
      const stepRate = Math.min(1, this.todaySteps/stepTarget)
      const minRate = Math.min(1, this.todayDuration/minuteTarget)
      this.goalProgress = Math.round(Math.min(1, (stepRate + minRate)/2) * 100) / 100
      
      this.trainingLoad = Math.min(500, Math.round((this.todayDuration * 6) + (this.avgHeartRate - 50)))
      this.reminderText = this.todayDuration < minuteTarget ? `今天还差 ${minuteTarget - this.todayDuration} 分钟运动` : '今日目标已完成，坚持不错'
      
      AppStorage.SetOrCreate('workout_today_steps', this.todaySteps)
      AppStorage.SetOrCreate('workout_today_minutes', this.todayDuration)
      AppStorage.SetOrCreate('workout_correct_rate', this.correctRate)
      AppStorage.SetOrCreate('workout_training_load', this.trainingLoad)
      AppStorage.SetOrCreate('workout_avg_heart_rate', this.avgHeartRate)
      AppStorage.SetOrCreate('workout_resting_heart_rate', this.restingHeartRate)
      AppStorage.SetOrCreate('workout_reminder_text', this.reminderText)
      
      console.log(`设备 ${deviceId} 已断开，剩余设备数据:`, {
        steps: this.todaySteps,
        minutes: this.todayDuration,
        connectedDevices: this.syncedDevices.size
      })
    }
  }

  private computeStats(): void {
    console.log('[WorkoutStore] computeStats 开始, useDeviceData=', this.useDeviceData)
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    let steps = 0
    let mins = 0
    let correct = 0
    let incorrect = 0
    let hr = 0
    let hrSamples = 0
    this.recentSessions = this.sessions.slice(0, 5)
    for (const s of this.sessions) {
      if (s.startAt >= today.getTime()) {
        steps += s.steps ?? Math.floor(s.duration/2)
        mins += Math.floor(s.duration/60)
        correct += s.correctCount ?? Math.floor(s.duration/60 * 8)
        incorrect += s.incorrectCount ?? Math.floor(s.duration/60 * 2)
        if (s.avgHeartRate) {
          hr += s.avgHeartRate
          hrSamples++
        }
      }
    }
    
    console.log('[WorkoutStore] computeStats 计算结果: steps=', steps, 'mins=', mins)
    if (!this.useDeviceData) {
      console.log('[WorkoutStore] 未使用设备数据，更新 AppStorage')
      this.todaySteps = steps
      this.todayDuration = mins
      this.todayCorrect = correct
      this.todayIncorrect = incorrect
      
      AppStorage.SetOrCreate('workout_today_steps', this.todaySteps)
      AppStorage.SetOrCreate('workout_today_minutes', this.todayDuration)
    } else {
      console.log('[WorkoutStore] 正在使用设备数据，保持当前值: steps=', this.todaySteps, 'mins=', this.todayDuration)
    }
    
    const stepTarget = (AppStorage.Get('goal_steps') as number) || 10000
    const minuteTarget = (AppStorage.Get('goal_minutes') as number) || 30
    const stepRate = Math.min(1, this.todaySteps/stepTarget)
    const minRate = Math.min(1, this.todayDuration/minuteTarget)
    this.goalProgress = Math.round(Math.min(1, (stepRate + minRate)/2) * 100) / 100
    
    const totalActions = this.todayCorrect + this.todayIncorrect
    if (totalActions > 0) {
      this.correctRate = Math.round(this.todayCorrect / totalActions * 100)
    }
    
    if (!this.useDeviceData && hrSamples > 0) {
      this.avgHeartRate = Math.round(hr / hrSamples)
    }
    
    this.trainingLoad = Math.min(500, Math.round((this.todayDuration * 6) + (this.avgHeartRate - 50)))
    this.reminderText = this.todayDuration < minuteTarget ? `今天还差 ${minuteTarget - this.todayDuration} 分钟运动` : '今日目标已完成，坚持不错'
    this.latestInsight = this.correctRate > 80 ? '动作稳定，可尝试提升节奏' : '动作略不稳定，注意核心收紧'
    
    if (!this.useDeviceData) {
      AppStorage.SetOrCreate('workout_correct_rate', this.correctRate)
      AppStorage.SetOrCreate('workout_training_load', this.trainingLoad)
      AppStorage.SetOrCreate('workout_avg_heart_rate', this.avgHeartRate)
      AppStorage.SetOrCreate('workout_resting_heart_rate', this.restingHeartRate)
      AppStorage.SetOrCreate('workout_reminder_text', this.reminderText)
    }
  }
}
