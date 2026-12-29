import { preferences } from '@kit.ArkData'
import { SolveRecord, CubeType } from '../models/types'

const RECORDS_KEY = 'solve_records'
const CURRENT_CUBE_TYPE_KEY = 'current_cube_type'
const OBSERVATION_ENABLED_KEY = 'observation_enabled'
const SHOW_SCRAMBLE_KEY = 'show_scramble'
const SCRAMBLE_NOTATION_KEY = 'scramble_notation'
const SHOW_PENALTY_DIALOG_KEY = 'show_penalty_dialog'
const DEFAULT_CUBE_TYPE: CubeType = CubeType.THREE
const DEFAULT_OBSERVATION_ENABLED: boolean = true
const DEFAULT_SHOW_SCRAMBLE: boolean = true
const DEFAULT_SCRAMBLE_NOTATION: string = 'english'

export class StorageHelper {
  private prefs: preferences.Preferences | null = null

  getSmartCubeAutoTiming(): boolean { return this.getSmartSetting('smart_cube_auto_timing') }
  getSmartCubeFollowGyro(): boolean { return this.getSmartSetting('smart_cube_follow_gyro') }
  setSmartCubeAutoTiming(value: boolean): void { this.setSmartSetting('smart_cube_auto_timing', value) }
  setSmartCubeFollowGyro(value: boolean): void { this.setSmartSetting('smart_cube_follow_gyro', value) }

  private getSmartSetting(key: string): boolean {
    try { return this.ensurePrefs().getSync(key, true) as boolean } catch (_) { return true }
  }
  private setSmartSetting(key: string, value: boolean): void {
    try {
      const prefs = this.ensurePrefs()
      prefs.putSync(key, value)
      prefs.flush().catch((error: Error) => {
        console.error('保存智能魔方设置失败：' + error.message)
      })
    } catch (error) { console.error('保存智能魔方设置失败：' + (error as Error).message) }
  }

  // 初始化 Preferences 实例
  init(context: Context): void {
    try {
      this.prefs = preferences.getPreferencesSync(context, { name: 'cube_timer' })
    } catch (e) {
      console.error('StorageHelper init failed: ' + (e as Error).message)
    }
  }

  // 确保 prefs 已初始化
  private ensurePrefs(): preferences.Preferences {
    if (!this.prefs) {
      throw new Error('StorageHelper 未初始化，请先调用 init(context)')
    }
    return this.prefs
  }

  // 添加一条记录
  addRecord(record: SolveRecord): void {
    const p = this.ensurePrefs()
    const records = this.getAllRecordsInternal(p)
    records.push(record)
    this.saveRecords(p, records)
  }

  // 获取记录列表（可按类型筛选）
  getRecords(cubeType?: CubeType): SolveRecord[] {
    const p = this.ensurePrefs()
    const records = this.getAllRecordsInternal(p)
    if (cubeType !== undefined) {
      return records.filter((r: SolveRecord) => r.cubeType === cubeType)
    }
    return records
  }

  // 删除一条记录
  deleteRecord(id: string): void {
    const p = this.ensurePrefs()
    const records = this.getAllRecordsInternal(p)
    const filtered = records.filter((r: SolveRecord) => r.id !== id)
    this.saveRecords(p, filtered)
  }

  // 更新记录（用于修改 penalty 等）
  updateRecord(record: SolveRecord): void {
    const p = this.ensurePrefs()
    const records = this.getAllRecordsInternal(p)
    const index = records.findIndex((r: SolveRecord) => r.id === record.id)
    if (index !== -1) {
      records[index] = record
      this.saveRecords(p, records)
    }
  }

  // 清空记录（可按类型筛选，不传则清空全部）
  clearRecords(cubeType?: CubeType): void {
    const p = this.ensurePrefs()
    if (cubeType !== undefined) {
      const records = this.getAllRecordsInternal(p)
      const remaining = records.filter((r: SolveRecord) => r.cubeType !== cubeType)
      this.saveRecords(p, remaining)
    } else {
      this.saveRecords(p, [])
    }
  }

  // 获取当前选择的魔方类型
  getCurrentCubeType(): CubeType {
    const p = this.ensurePrefs()
    try {
      const stored = p.getSync(CURRENT_CUBE_TYPE_KEY, DEFAULT_CUBE_TYPE) as string
      // 验证存储的值是否为有效的 CubeType
      const validTypes: string[] = [
        CubeType.TWO, CubeType.THREE, CubeType.FOUR, CubeType.FIVE,
        CubeType.PYRA, CubeType.MEGA, CubeType.SKEWB, CubeType.SQ1
      ]
      if (validTypes.includes(stored as CubeType)) {
        return stored as CubeType
      }
    } catch (e) {
      console.error('getCurrentCubeType failed: ' + (e as Error).message)
    }
    return DEFAULT_CUBE_TYPE
  }

  // 设置当前魔方类型
  setCurrentCubeType(type: CubeType): void {
    const p = this.ensurePrefs()
    try {
      p.putSync(CURRENT_CUBE_TYPE_KEY, type)
      p.flushSync()
    } catch (e) {
      console.error('setCurrentCubeType failed: ' + (e as Error).message)
    }
  }

  // 获取是否启用WCA观察功能
  getObservationEnabled(): boolean {
    const p = this.ensurePrefs()
    try {
      return p.getSync(OBSERVATION_ENABLED_KEY, DEFAULT_OBSERVATION_ENABLED) as boolean
    } catch (e) {
      console.error('getObservationEnabled failed: ' + (e as Error).message)
    }
    return DEFAULT_OBSERVATION_ENABLED
  }

  // 设置是否启用WCA观察功能
  setObservationEnabled(enabled: boolean): void {
    const p = this.ensurePrefs()
    try {
      p.putSync(OBSERVATION_ENABLED_KEY, enabled)
      p.flushSync()
    } catch (e) {
      console.error('setObservationEnabled failed: ' + (e as Error).message)
    }
  }

  // 获取是否显示打乱公式
  getShowScramble(): boolean {
    const p = this.ensurePrefs()
    try {
      return p.getSync(SHOW_SCRAMBLE_KEY, DEFAULT_SHOW_SCRAMBLE) as boolean
    } catch (e) {
      console.error('getShowScramble failed: ' + (e as Error).message)
    }
    return DEFAULT_SHOW_SCRAMBLE
  }

  // 设置是否显示打乱公式
  setShowScramble(show: boolean): void {
    const p = this.ensurePrefs()
    try {
      p.putSync(SHOW_SCRAMBLE_KEY, show)
      p.flushSync()
    } catch (e) {
      console.error('setShowScramble failed: ' + (e as Error).message)
    }
  }

  // 获取是否在计时结束后弹出惩罚选择弹窗
  getShowPenaltyDialog(): boolean {
    const p = this.ensurePrefs()
    try {
      return p.getSync(SHOW_PENALTY_DIALOG_KEY, false) as boolean
    } catch (e) {
      console.error('getShowPenaltyDialog failed: ' + (e as Error).message)
    }
    return false
  }

  // 设置是否在计时结束后弹出惩罚选择弹窗
  setShowPenaltyDialog(show: boolean): void {
    const p = this.ensurePrefs()
    try {
      p.putSync(SHOW_PENALTY_DIALOG_KEY, show)
      p.flushSync()
    } catch (e) {
      console.error('setShowPenaltyDialog failed: ' + (e as Error).message)
    }
  }

  // 获取打乱公式显示记法：'english' 或 'sun'
  getScrambleNotation(): string {
    const p = this.ensurePrefs()
    try {
      return p.getSync(SCRAMBLE_NOTATION_KEY, DEFAULT_SCRAMBLE_NOTATION) as string
    } catch (e) {
      console.error('getScrambleNotation failed: ' + (e as Error).message)
    }
    return DEFAULT_SCRAMBLE_NOTATION
  }

  // 设置打乱公式显示记法
  setScrambleNotation(notation: string): void {
    const p = this.ensurePrefs()
    try {
      p.putSync(SCRAMBLE_NOTATION_KEY, notation)
      p.flushSync()
    } catch (e) {
      console.error('setScrambleNotation failed: ' + (e as Error).message)
    }
  }

  // 内部方法：从 Preferences 读取全部记录
  private getAllRecordsInternal(p: preferences.Preferences): SolveRecord[] {
    try {
      const jsonStr = p.getSync(RECORDS_KEY, '[]') as string
      return JSON.parse(jsonStr) as SolveRecord[]
    } catch (e) {
      return []
    }
  }

  // 内部方法：将记录列表保存到 Preferences
  private saveRecords(p: preferences.Preferences, records: SolveRecord[]): void {
    try {
      const jsonStr = JSON.stringify(records)
      p.putSync(RECORDS_KEY, jsonStr)
      p.flushSync()
    } catch (e) {
      console.error('saveRecords failed: ' + (e as Error).message)
    }
  }
}

// 导出单例实例
export const storageHelper = new StorageHelper()
