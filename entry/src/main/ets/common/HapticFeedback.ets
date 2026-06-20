import { vibrator } from '@kit.SensorServiceKit';
import { SettingManager } from '../storage/SettingManager';

/**
 * 统一管理轻量触觉反馈。
 * 模拟器、电视或不支持振动的设备会直接静默降级，不影响游戏操作。
 */
export class HapticFeedback {
  static async openCell(): Promise<void> {
    await HapticFeedback.vibrate(8);
  }

  static async toggleFlag(): Promise<void> {
    await HapticFeedback.vibrate(18);
  }

  private static async vibrate(duration: number): Promise<void> {
    if (!SettingManager.isVibrationEnabled()) {
      return;
    }
    try {
      await vibrator.startVibration(
        { type: 'time', duration: duration },
        { usage: 'touch' }
      );
    } catch (_) {
      // 当前设备不支持振动或振动调用失败时，不影响主流程。
    }
  }
}
