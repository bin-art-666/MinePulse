import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { GlassButton, GlassButtonType } from '../components/GlassButton';
import { GlassCard, GlassTone } from '../components/GlassCard';
import { PageHeader } from '../components/PageHeader';
import { RadarBackground } from '../components/RadarBackground';
import { RankManager } from '../storage/RankManager';
import { SettingManager } from '../storage/SettingManager';
import { MineTheme } from '../theme/ThemeConfig';

@Entry
@Component
struct SettingPage {
  @State vibrationEnabled: boolean = true;
  @State confirmClear: boolean = false;
  @StorageProp('safeAreaTop') safeAreaTop: number = 32;
  @StorageProp('safeAreaBottom') safeAreaBottom: number = 16;

  onPageShow(): void {
    this.vibrationEnabled = SettingManager.isVibrationEnabled();
    this.confirmClear = false;
  }

  private async changeVibration(enabled: boolean): Promise<void> {
    this.vibrationEnabled = enabled;
    await SettingManager.setVibrationEnabled(enabled);
  }

  private async clearRanks(): Promise<void> {
    if (!this.confirmClear) {
      this.confirmClear = true;
      return;
    }
    await RankManager.clearBestTimes();
    this.confirmClear = false;
    promptAction.showToast({ message: '最佳成绩已清空' });
  }

  build() {
    Stack() {
      RadarBackground()

      Column({ space: 18 }) {
        PageHeader({
          title: '设置',
          subtitle: '调整雷区终端反馈',
          onBack: () => router.back()
        })

        GlassCard() {
          Row() {
            Column({ space: 5 }) {
              Text('触觉反馈')
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontColor(MineTheme.TEXT)
              Text('开格和插旗时提供轻微振动')
                .fontSize(11)
                .fontColor(MineTheme.MUTED_TEXT)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.vibrationEnabled })
              .selectedColor(MineTheme.PRIMARY)
              .switchPointColor(MineTheme.SECONDARY)
              .onChange((enabled: boolean) => this.changeVibration(enabled))
          }
        }

        GlassCard({ tone: GlassTone.DANGER }) {
          Column({ space: 12 }) {
            Column({ space: 5 }) {
              Text('成绩数据')
                .width('100%')
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontColor(MineTheme.TEXT)
              Text('清除简单、普通和困难模式的最佳时间')
                .width('100%')
                .fontSize(11)
                .fontColor(MineTheme.MUTED_TEXT)
            }

            GlassButton({
              label: this.confirmClear ? '再次点击确认清空' : '清空排行榜',
              type: GlassButtonType.DANGER,
              onTap: () => this.clearRanks()
            })
          }
        }

        Blank()
      }
      .width('100%')
      .height('100%')
      .padding({
        top: this.safeAreaTop + 10,
        left: 20,
        right: 20,
        bottom: this.safeAreaBottom + 8
      })
    }
    .width('100%')
    .height('100%')
  }
}
