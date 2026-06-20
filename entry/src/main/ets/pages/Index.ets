import { router } from '@kit.ArkUI';
import { GameRoutes } from '../common/GameConstants';
import { TimeFormatter } from '../common/TimeFormatter';
import { GlassButton, GlassButtonType } from '../components/GlassButton';
import { GlassCard } from '../components/GlassCard';
import { RadarBackground } from '../components/RadarBackground';
import { DIFFICULTY_CONFIGS, DifficultyConfig } from '../models/Difficulty';
import { BestTimeSnapshot, RankManager } from '../storage/RankManager';
import { MineTheme } from '../theme/ThemeConfig';

@Entry
@Component
struct Index {
  @State easyBest: number = -1;
  @State normalBest: number = -1;
  @State hardBest: number = -1;
  @StorageProp('safeAreaTop') safeAreaTop: number = 32;
  @StorageProp('safeAreaBottom') safeAreaBottom: number = 16;

  onPageShow(): void {
    const snapshot: BestTimeSnapshot = RankManager.getAllBestTimes();
    this.easyBest = snapshot.easy;
    this.normalBest = snapshot.normal;
    this.hardBest = snapshot.hard;
  }

  private navigate(url: string): void {
    router.pushUrl({ url: url });
  }

  private bestFor(config: DifficultyConfig): number {
    if (config.difficulty === DIFFICULTY_CONFIGS[0].difficulty) {
      return this.easyBest;
    }
    if (config.difficulty === DIFFICULTY_CONFIGS[1].difficulty) {
      return this.normalBest;
    }
    return this.hardBest;
  }

  @Builder
  private BestTile(config: DifficultyConfig): void {
    Column({ space: 3 }) {
      Text(this.bestFor(config) < 0 ? '--:--' : TimeFormatter.format(this.bestFor(config)))
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.bestFor(config) < 0 ? MineTheme.MUTED_TEXT : MineTheme.PRIMARY)
      Text(config.displayName.replace('模式', ''))
        .fontSize(10)
        .fontColor(MineTheme.MUTED_TEXT)
    }
    .layoutWeight(1)
  }

  build() {
    Stack() {
      RadarBackground()

      Column({ space: 18 }) {
        Blank()

        Column({ space: 7 }) {
          Text('MINE PULSE')
            .fontSize(42)
            .fontWeight(FontWeight.Bold)
            .fontColor(MineTheme.TEXT)
            .letterSpacing(4)
            .textShadow({ radius: 18, color: '#8861E5FF' })
          Text('雷影脉冲')
            .fontSize(21)
            .fontWeight(FontWeight.Medium)
            .fontColor(MineTheme.PRIMARY)
          Text('在脉冲光影中解开隐藏雷区')
            .margin({ top: 5 })
            .fontSize(14)
            .fontColor(MineTheme.MUTED_TEXT)
        }

        GlassCard() {
          Column({ space: 12 }) {
            Text('雷区终端')
              .width('100%')
              .fontSize(13)
              .fontColor(MineTheme.MUTED_TEXT)
            GlassButton({
              label: '开始扫描',
              type: GlassButtonType.PRIMARY,
              buttonHeight: 56,
              onTap: () => this.navigate(GameRoutes.DIFFICULTY)
            })
            GlassButton({
              label: '最佳成绩',
              onTap: () => this.navigate(GameRoutes.RANK)
            })
            Row({ space: 10 }) {
              GlassButton({
                label: '设置',
                buttonWidth: '48%',
                onTap: () => this.navigate(GameRoutes.SETTINGS)
              })
              GlassButton({
                label: '关于',
                buttonWidth: '48%',
                onTap: () => this.navigate(GameRoutes.ABOUT)
              })
            }
            .width('100%')
          }
        }

        GlassCard({
          cardPadding: 15,
          cardRadius: MineTheme.RADIUS_MEDIUM
        }) {
          Column({ space: 10 }) {
            Text('当前最佳')
              .width('100%')
              .fontSize(11)
              .fontColor(MineTheme.MUTED_TEXT)
            Row() {
              ForEach(DIFFICULTY_CONFIGS, (config: DifficultyConfig) => {
                this.BestTile(config)
              }, (config: DifficultyConfig) => config.difficulty)
            }
            .width('100%')
          }
        }

        Blank()

        Text('点击开启格子 · 长按标记雷区')
          .fontSize(12)
          .fontColor(MineTheme.MUTED_TEXT)
          .margin({ bottom: 18 })
      }
      .width('100%')
      .height('100%')
      .padding({
        top: this.safeAreaTop + 8,
        left: 22,
        right: 22,
        bottom: this.safeAreaBottom
      })
    }
    .width('100%')
    .height('100%')
  }
}
