import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { display, window } from '@kit.ArkUI';
import { RankManager } from '../storage/RankManager';
import { SettingManager } from '../storage/SettingManager';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  private mainWindow?: window.Window;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    AppStorage.setOrCreate('appInBackground', false);
    // 页面背景可以铺到系统栏后方，但前景内容需要使用真实安全区避让。
    AppStorage.setOrCreate('safeAreaTop', 32);
    AppStorage.setOrCreate('safeAreaBottom', 16);
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  async onWindowStageCreate(windowStage: window.WindowStage): Promise<void> {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    try {
      // 让页面背景延伸到状态栏和导航栏后方，消除全面屏设备上的上下白边。
      this.mainWindow = windowStage.getMainWindowSync();
      await this.mainWindow.setWindowLayoutFullScreen(true);
      await this.mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: '#FFFFFFFF',
        navigationBarContentColor: '#FFFFFFFF'
      });
      this.updateSafeArea();
      // 横竖屏切换、系统导航方式变化时重新计算，避免内容被刘海或手势条遮挡。
      this.mainWindow.on('avoidAreaChange', () => this.updateSafeArea());
    } catch (err) {
      // 系统栏配置失败时仍继续加载页面，避免影响游戏启动。
      hilog.warn(DOMAIN, 'MinePulse', 'Failed to configure full screen. Cause: %{public}s', JSON.stringify(err));
    }

    try {
      await RankManager.init(this.context);
      await SettingManager.init(this.context);
    } catch (err) {
      // 本地存储异常时仍允许进入游戏，排行榜按暂无记录处理。
      hilog.error(DOMAIN, 'MinePulse', 'Failed to init ranks. Cause: %{public}s', JSON.stringify(err));
    }

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    if (this.mainWindow) {
      this.mainWindow.off('avoidAreaChange');
      this.mainWindow = undefined;
    }
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    AppStorage.set('appInBackground', false);
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    AppStorage.set('appInBackground', true);
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }

  private updateSafeArea(): void {
    if (!this.mainWindow) {
      return;
    }
    try {
      const density = display.getDefaultDisplaySync().densityPixels;
      const systemArea = this.mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      const cutoutArea = this.mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_CUTOUT);
      const navigationArea =
        this.mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);

      const topPx = Math.max(systemArea.topRect.height, cutoutArea.topRect.height);
      const bottomPx = Math.max(systemArea.bottomRect.height, navigationArea.bottomRect.height);
      AppStorage.set('safeAreaTop', Math.ceil(topPx / density));
      AppStorage.set('safeAreaBottom', Math.ceil(bottomPx / density));
    } catch (err) {
      // 查询失败时保留默认安全距离，仍可保证常见全面屏设备上的内容可见。
      hilog.warn(DOMAIN, 'MinePulse', 'Failed to update safe area. Cause: %{public}s',
        JSON.stringify(err));
    }
  }
}
