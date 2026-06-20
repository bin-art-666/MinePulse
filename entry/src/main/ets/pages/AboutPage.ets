import { router } from '@kit.ArkUI';
import { GlassCard, GlassTone } from '../components/GlassCard';
import { PageHeader } from '../components/PageHeader';
import { RadarBackground } from '../components/RadarBackground';
import { MineTheme } from '../theme/ThemeConfig';

@Entry
@Component
struct AboutPage {
  @StorageProp('safeAreaTop') safeAreaTop: number = 32;
  @StorageProp('safeAreaBottom') safeAreaBottom: number = 16;

  build() {
    Stack() {
      RadarBackground()

      Column({ space: 17 }) {
        PageHeader({
          title: '关于 Mine Pulse',
          subtitle: '雷影脉冲 · 经典扫雷的现代演绎',
          onBack: () => router.back()
        })

        GlassCard({ tone: GlassTone.ACCENT }) {
          Column({ space: 10 }) {
            Text('MINE PULSE')
              .fontSize(27)
              .fontWeight(FontWeight.Bold)
              .fontColor(MineTheme.PRIMARY)
              .letterSpacing(2)
            Text('在脉冲光影中解开隐藏雷区')
              .fontSize(14)
              .fontColor(MineTheme.TEXT)
            Text('一款专为 HarmonyOS 打造的轻量扫雷游戏，融合首击安全、雷达扫描视觉与液态玻璃界面。')
              .fontSize(13)
              .lineHeight(21)
              .fontColor(MineTheme.MUTED_TEXT)
              .textAlign(TextAlign.Center)
          }
        }

        GlassCard() {
          Column({ space: 11 }) {
            this.InfoRow('版本', '1.0.0')
            Divider().color(MineTheme.PANEL_BORDER)
            this.InfoRow('系统', 'HarmonyOS')
            this.InfoRow('语言', 'ArkTS')
            this.InfoRow('界面', 'ArkUI')
          }
        }

        GlassCard() {
          Column({ space: 7 }) {
            Text('当前版本')
              .width('100%')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(MineTheme.TEXT)
            Text('已完成核心扫雷、计时暂停、最佳成绩、排行榜，以及液态玻璃视觉升级。')
              .width('100%')
              .fontSize(12)
              .lineHeight(20)
              .fontColor(MineTheme.MUTED_TEXT)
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

  @Builder
  private InfoRow(label: string, value: string): void {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor(MineTheme.MUTED_TEXT)
      Blank()
      Text(value)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(MineTheme.TEXT)
    }
    .width('100%')
  }
}
