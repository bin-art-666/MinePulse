import { router } from '@kit.ArkUI';
import { GameRouteParams, GameRoutes } from '../common/GameConstants';
import { DifficultyCard } from '../components/DifficultyCard';
import { PageHeader } from '../components/PageHeader';
import { RadarBackground } from '../components/RadarBackground';
import { DIFFICULTY_CONFIGS, DifficultyConfig } from '../models/Difficulty';
import { MineTheme } from '../theme/ThemeConfig';

@Entry
@Component
struct DifficultyPage {
  @StorageProp('safeAreaTop') safeAreaTop: number = 32;
  @StorageProp('safeAreaBottom') safeAreaBottom: number = 16;

  private openGame(config: DifficultyConfig): void {
    const params = new GameRouteParams();
    params.difficulty = config.difficulty;
    router.pushUrl({ url: GameRoutes.GAME, params: params });
  }

  build() {
    Stack() {
      RadarBackground()

      Column({ space: 18 }) {
        PageHeader({
          title: '选择难度',
          subtitle: '首次点击周围 3×3 区域受到保护',
          onBack: () => router.back()
        })

        ForEach(DIFFICULTY_CONFIGS, (config: DifficultyConfig, index: number) => {
          DifficultyCard({
            config: config,
            accentColor: index === 0 ? MineTheme.SUCCESS :
              (index === 1 ? MineTheme.PRIMARY : '#C48AFF'),
            onChoose: () => this.openGame(config)
          })
        }, (config: DifficultyConfig) => config.difficulty)

        Blank()

        Text('困难模式格子更紧凑，请保持准确触控。')
          .fontSize(12)
          .fontColor(MineTheme.MUTED_TEXT)
          .textAlign(TextAlign.Center)
          .margin({ bottom: 16 })
      }
      .width('100%')
      .height('100%')
      .padding({
        top: this.safeAreaTop + 10,
        left: 20,
        right: 20,
        bottom: this.safeAreaBottom
      })
    }
    .width('100%')
    .height('100%')
  }
}
