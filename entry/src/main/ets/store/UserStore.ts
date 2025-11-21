import { ApiService } from '../network/ApiService'

export class UserStore {
  private static instance: UserStore
  static getInstance(): UserStore { return this.instance ?? (this.instance = new UserStore()) }

  token: string = ''
  isLoggedIn: boolean = false

  constructor() {
    const t = AppStorage.Get('userToken') as string
    if (t) { this.token = t; this.isLoggedIn = true }
  }

  setToken(t: string) {
    this.token = t
    this.isLoggedIn = !!t
    if (t) AppStorage.SetOrCreate('userToken', t); else AppStorage.Delete('userToken')
  }

  async logout() {
    try { await ApiService.logout() } catch {}
    this.setToken('')
  }
}

