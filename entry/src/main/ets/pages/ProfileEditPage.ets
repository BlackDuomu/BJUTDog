import router from '@ohos.router'
import { User } from '../model/User'
import promptAction from '@ohos.promptAction'

@Entry
@Component
export struct ProfileEditPage {
  @State userInfo: User = {
    id: 1,
    username: '',
    phone: '',
    createTime: ''
  }
  @State isEditing: boolean = false
  @State editRealName: string = ''
  @State editStudentId: string = ''
  @State editAge: string = ''
  @State editHeight: string = ''
  @State editWeight: string = ''
  @State editTargetWeight: string = ''

  aboutToAppear() {
    this.loadUserInfo()
  }

  private loadUserInfo(): void {
    const storedUser = AppStorage.Get('userInfo') as User
    if (storedUser) {
      this.userInfo = {
        id: storedUser.id,
        username: storedUser.username,
        phone: storedUser.phone,
        createTime: storedUser.createTime,
        avatar: storedUser.avatar,
        nickname: storedUser.nickname,
        realName: storedUser.realName,
        studentId: storedUser.studentId,
        age: storedUser.age,
        gender: storedUser.gender,
        height: storedUser.height,
        weight: storedUser.weight,
        targetWeight: storedUser.targetWeight
      }
    } else {
      this.userInfo = {
        id: 1,
        username: '用户',
        phone: '138****1234',
        createTime: new Date().toISOString(),
        realName: '',
        studentId: '',
        age: 20,
        gender: '男',
        height: 170,
        weight: 65,
        targetWeight: 60
      }
    }
    
    this.editRealName = this.userInfo.realName || ''
    this.editStudentId = this.userInfo.studentId || ''
    this.editAge = this.userInfo.age?.toString() || ''
    this.editHeight = this.userInfo.height?.toString() || ''
    this.editWeight = this.userInfo.weight?.toString() || ''
    this.editTargetWeight = this.userInfo.targetWeight?.toString() || ''
  }

  private saveUserInfo(): void {
    if (!this.editRealName || this.editRealName.trim() === '') {
      promptAction.showToast({
        message: '请输入真实姓名',
        duration: 2000
      })
      return
    }

    if (!this.editStudentId || this.editStudentId.trim() === '') {
      promptAction.showToast({
        message: '请输入学号',
        duration: 2000
      })
      return
    }

    this.userInfo.realName = this.editRealName
    this.userInfo.studentId = this.editStudentId
    this.userInfo.age = parseInt(this.editAge) || undefined
    this.userInfo.height = parseInt(this.editHeight) || undefined
    this.userInfo.weight = parseFloat(this.editWeight) || undefined
    this.userInfo.targetWeight = parseFloat(this.editTargetWeight) || undefined

    AppStorage.SetOrCreate('userInfo', this.userInfo)
    
    promptAction.showToast({
      message: '保存成功',
      duration: 2000
    })
    
    this.isEditing = false
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .fillColor('#333333')
          .onClick(() => router.back())
        
        Text('个人信息')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
        
        Blank()
        
        if (this.isEditing) {
          Button('保存')
            .height(32)
            .fontSize(14)
            .backgroundColor('#FF6B35')
            .onClick(() => this.saveUserInfo())
        } else {
          Button('编辑')
            .height(32)
            .fontSize(14)
            .backgroundColor('#FF6B35')
            .onClick(() => {
              this.editRealName = this.userInfo.realName || ''
              this.editStudentId = this.userInfo.studentId || ''
              this.editAge = this.userInfo.age?.toString() || ''
              this.editHeight = this.userInfo.height?.toString() || ''
              this.editWeight = this.userInfo.weight?.toString() || ''
              this.editTargetWeight = this.userInfo.targetWeight?.toString() || ''
              this.isEditing = true
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          this.AvatarSection()
          this.BasicInfoSection()
          this.PhysicalInfoSection()
        }
        .width('100%')
      }
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder AvatarSection() {
    Column() {
      Image(this.userInfo.avatar || $r('app.media.default_avatar'))
        .width(80)
        .height(80)
        .borderRadius(40)
        .objectFit(ImageFit.Cover)
      
      if (this.isEditing) {
        Text('点击更换头像')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 8 })
      }
    }
    .width('100%')
    .padding(24)
    .margin({ top: 16, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder BasicInfoSection() {
    Column() {
      Text('基本信息')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 })
      
      this.EditableField('真实姓名', this.editRealName, (value: string) => {
        this.editRealName = value
      }, this.isEditing)
      
      this.EditableField('学号', this.editStudentId, (value: string) => {
        this.editStudentId = value
      }, this.isEditing)
      
      Row() {
        Text('手机号')
          .fontSize(14)
          .fontColor('#666666')
          .width(80)
        Text(this.userInfo.phone || '未设置')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })
      
      this.GenderPicker()
      
      this.EditableField('年龄', this.editAge, (value: string) => {
        this.editAge = value
      }, this.isEditing, 'number')
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder PhysicalInfoSection() {
    Column() {
      Text('身体数据')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 16 })
      
      this.EditableFieldWithUnit('身高', this.editHeight, (value: string) => {
        this.editHeight = value
      }, this.isEditing, 'cm')
      
      this.EditableFieldWithUnit('体重', this.editWeight, (value: string) => {
        this.editWeight = value
      }, this.isEditing, 'kg')
      
      this.EditableFieldWithUnit('目标体重', this.editTargetWeight, (value: string) => {
        this.editTargetWeight = value
      }, this.isEditing, 'kg')
      
      if (this.userInfo.height && this.userInfo.weight) {
        this.BMIDisplay()
      }
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16, left: 16, right: 16, bottom: 16 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  @Builder EditableField(
    label: string,
    value: string,
    onChange: (value: string) => void,
    editable: boolean,
    inputType: string = 'text'
  ) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .width(80)
      
      if (editable) {
        TextInput({ text: value })
          .layoutWeight(1)
          .fontSize(14)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .type(inputType === 'number' ? InputType.Number : InputType.Normal)
          .onChange((newValue: string) => onChange(newValue))
      } else {
        Text(value || '未设置')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)
      }
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  @Builder EditableFieldWithUnit(
    label: string,
    value: string,
    onChange: (value: string) => void,
    editable: boolean,
    unit: string
  ) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .width(80)
      
      if (editable) {
        TextInput({ text: value })
          .layoutWeight(1)
          .fontSize(14)
          .backgroundColor('#F5F5F5')
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .type(InputType.Number)
          .onChange((newValue: string) => onChange(newValue))
      } else {
        Text(value || '未设置')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)
      }
      
      Text(unit)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ left: 8 })
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  @Builder GenderPicker() {
    Row() {
      Text('性别')
        .fontSize(14)
        .fontColor('#666666')
        .width(80)
      
      if (this.isEditing) {
        Row() {
          Button('男')
            .fontSize(14)
            .height(36)
            .backgroundColor(this.userInfo.gender === '男' ? '#FF6B35' : '#F5F5F5')
            .fontColor(this.userInfo.gender === '男' ? Color.White : '#333333')
            .onClick(() => {
              this.userInfo.gender = '男'
            })
          
          Button('女')
            .fontSize(14)
            .height(36)
            .margin({ left: 12 })
            .backgroundColor(this.userInfo.gender === '女' ? '#FF6B35' : '#F5F5F5')
            .fontColor(this.userInfo.gender === '女' ? Color.White : '#333333')
            .onClick(() => {
              this.userInfo.gender = '女'
            })
        }
        .layoutWeight(1)
      } else {
        Text(this.userInfo.gender || '未设置')
          .fontSize(14)
          .fontColor('#333333')
          .layoutWeight(1)
      }
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  @Builder BMIDisplay() {
    Column() {
      Row() {
        Text('BMI指数')
          .fontSize(14)
          .fontColor('#666666')
        
        Blank()
        
        Text(this.calculateBMI())
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getBMIColor())
      }
      
      Text(this.getBMIStatus())
        .fontSize(12)
        .fontColor('#999999')
        .alignSelf(ItemAlign.End)
        .margin({ top: 4 })
    }
    .width('100%')
    .padding(16)
    .margin({ top: 16 })
    .backgroundColor('#F8F9FA')
    .borderRadius(8)
  }

  private calculateBMI(): string {
    if (!this.userInfo.height || !this.userInfo.weight) {
      return '--'
    }
    const heightInMeters = this.userInfo.height / 100
    const bmi = this.userInfo.weight / (heightInMeters * heightInMeters)
    return bmi.toFixed(1)
  }

  private getBMIStatus(): string {
    if (!this.userInfo.height || !this.userInfo.weight) {
      return ''
    }
    const heightInMeters = this.userInfo.height / 100
    const bmi = this.userInfo.weight / (heightInMeters * heightInMeters)
    
    if (bmi < 18.5) {
      return '偏瘦'
    } else if (bmi < 24) {
      return '正常'
    } else if (bmi < 28) {
      return '超重'
    } else {
      return '肥胖'
    }
  }

  private getBMIColor(): string {
    if (!this.userInfo.height || !this.userInfo.weight) {
      return '#999999'
    }
    const heightInMeters = this.userInfo.height / 100
    const bmi = this.userInfo.weight / (heightInMeters * heightInMeters)
    
    if (bmi < 18.5) {
      return '#FFA500'
    } else if (bmi < 24) {
      return '#4CAF50'
    } else if (bmi < 28) {
      return '#FF9800'
    } else {
      return '#FF5722'
    }
  }
}

