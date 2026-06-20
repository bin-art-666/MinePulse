import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

/**
 * 第三阶段只保存振动开关，后续设置项可继续集中扩展。
 */
export class SettingManager {
  private static store: preferences.Preferences | null = null;
  private static readonly FILE_NAME: string = 'mine_pulse_preferences';
  private static readonly VIBRATION_KEY: string = 'vibrationEnabled';
  private static vibrationEnabled: boolean = true;

  static async init(context: common.Context): Promise<void> {
    try {
      if (SettingManager.store === null) {
        SettingManager.store = await preferences.getPreferences(context, SettingManager.FILE_NAME);
      }
      SettingManager.vibrationEnabled =
        Boolean(SettingManager.store.getSync(SettingManager.VIBRATION_KEY, true));
    } catch (_) {
      SettingManager.store = null;
      SettingManager.vibrationEnabled = true;
    }
    AppStorage.setOrCreate('vibrationEnabled', SettingManager.vibrationEnabled);
  }

  static isVibrationEnabled(): boolean {
    return SettingManager.vibrationEnabled;
  }

  static async setVibrationEnabled(enabled: boolean): Promise<void> {
    SettingManager.vibrationEnabled = enabled;
    AppStorage.setOrCreate('vibrationEnabled', enabled);
    if (SettingManager.store === null) {
      return;
    }
    try {
      SettingManager.store.putSync(SettingManager.VIBRATION_KEY, enabled);
      await SettingManager.store.flush();
    } catch (_) {
      // 设置保存失败时仍保留当前进程内状态。
    }
  }
}
