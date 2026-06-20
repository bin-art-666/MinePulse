import { router } from '@kit.ArkUI';
import { TimeFormatter } from '../common/TimeFormatter';
import { GlassCard, GlassTone } from '../components/GlassCard';
import { PageHeader } from '../components/PageHeader';
import { RadarBackground } from '../components/RadarBackground';
import { DIFFICULTY_CONFIGS, DifficultyConfig } from '../models/Difficulty';
import { BestTimeSnapshot, RankManager } from '../storage/RankManager';
import { MineTheme } from '../theme/ThemeConfig';

@Entry
@Component
struct RankPage {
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

  private bestFor(config: DifficultyConfig): number {
    if (config.difficulty === DIFFICULTY_CONFIGS[0].difficulty) {
      return this.easyBest;
    }
    if (config.difficulty === DIFFICULTY_CONFIGS[1].difficulty) {
      return this.normalBest;
    }
    return this.hardBest;
  }

  private displayTime(seconds: number): string {
    return seconds < 0 ? '暂无记录' : TimeFormatter.format(seconds);
  }

  private accent(index: number): string {
    if (index === 0) {
      return MineTheme.SUCCESS;
    }
    if (index === 1) {
      return MineTheme.PRIMARY;
    }
    return '#C48AFF';
  }

  @Builder
  private RankCard(config: DifficultyConfig, index: number): void {
    GlassCard({
      tone: this.bestFor(config) < 0 ? GlassTone.NORMAL : GlassTone.ACCENT
    }) {
      Row() {
        Column({ space: 5 }) {
          Text(config.displayName)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(MineTheme.TEXT)
          Text(`${config.rows} × ${config.cols} · ${config.mineCount} 雷`)
            .fontSize(12)
            .fontColor(MineTheme.MUTED_TEXT)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Column({ space: 4 }) {
          Text(this.displayTime(this.bestFor(config)))
            .fontSize(this.bestFor(config) < 0 ? 15 : 25)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.bestFor(config) < 0 ? MineTheme.MUTED_TEXT : this.accent(index))
            .textShadow({
              radius: this.bestFor(config) < 0 ? 0 : 12,
              color: this.accent(index) + '77'
            })
          Text('最佳时间')
            .fontSize(10)
            .fontColor(MineTheme.MUTED_TEXT)
        }
      }
    }
  }

  build() {
    Stack() {
      RadarBackground()

      Column({ space: 17 }) {
        PageHeader({
          title: '最佳成绩',
          subtitle: '每个难度保留最快通关时间',
          onBack: () => router.back()
        })

        ForEach(DIFFICULTY_CONFIGS, (config: DifficultyConfig, index: number) => {
          this.RankCard(config, index)
        }, (config: DifficultyConfig) => config.difficulty)

        if (this.easyBest < 0 && this.normalBest < 0 && this.hardBest < 0) {
          Column({ space: 7 }) {
            Text('◎')
              .fontSize(40)
              .fontColor(MineTheme.PRIMARY)
            Text('完成一次雷区扫描后，成绩会出现在这里')
              .fontSize(12)
              .fontColor(MineTheme.MUTED_TEXT)
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .margin({ top: 12 })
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
