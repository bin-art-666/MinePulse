import { router } from '@kit.ArkUI';
import { GameRouteParams, GameRoutes } from '../common/GameConstants';
import { HapticFeedback } from '../common/HapticFeedback';
import { GameBoard } from '../components/GameBoard';
import { GameHud } from '../components/GameHud';
import { GlassButton, GlassButtonType } from '../components/GlassButton';
import { PauseDialog } from '../components/PauseDialog';
import { RadarBackground } from '../components/RadarBackground';
import { ResultPanel } from '../components/ResultPanel';
import { MineEngine } from '../engine/MineEngine';
import { GameTimer } from '../engine/GameTimer';
import { DIFFICULTY_CONFIGS, getDifficultyConfig } from '../models/Difficulty';
import { GameState, GameStatus } from '../models/GameState';
import { RankManager } from '../storage/RankManager';
import { MineTheme } from '../theme/ThemeConfig';

@Entry
@Component
struct GamePage {
  private engine: MineEngine = new MineEngine();
  private timer: GameTimer = new GameTimer(() => this.handleTimerTick());
  private pageInitialized: boolean = false;
  private gameResultHandled: boolean = false;
  @State gameState: GameState = this.engine.createGame(DIFFICULTY_CONFIGS[0]);
  @State isNewBest: boolean = false;
  @StorageLink('appInBackground') @Watch('onAppBackgroundChanged') appInBackground: boolean = false;
  @StorageProp('safeAreaTop') safeAreaTop: number = 32;
  @StorageProp('safeAreaBottom') safeAreaBottom: number = 16;

  onPageShow(): void {
    // 从后台回到同一页面时不能重新生成棋盘。
    if (this.pageInitialized) {
      return;
    }
    const params = router.getParams() as GameRouteParams;
    const difficulty = params && params.difficulty ?
      params.difficulty : DIFFICULTY_CONFIGS[0].difficulty;
    this.gameState = this.engine.createGame(getDifficultyConfig(difficulty));
    this.pageInitialized = true;
  }

  aboutToDisappear(): void {
    this.timer.stop();
  }

  onAppBackgroundChanged(): void {
    if (this.appInBackground && this.gameState.status === GameStatus.RUNNING) {
      this.pauseGame();
    }
  }

  private handleTimerTick(): void {
    const nextState = this.engine.tickTime(this.gameState);
    if (nextState === this.gameState) {
      this.timer.stop();
      return;
    }
    this.gameState = nextState;
  }

  private openCell(row: number, col: number): void {
    const oldStatus = this.gameState.status;
    const nextState = this.engine.openCell(this.gameState, row, col);
    if (nextState === this.gameState) {
      return;
    }

    this.gameState = nextState;
    HapticFeedback.openCell();

    if (oldStatus === GameStatus.READY && nextState.status === GameStatus.RUNNING) {
      this.timer.start();
    }
    if (nextState.status === GameStatus.WON || nextState.status === GameStatus.LOST) {
      this.finishGame(nextState.status);
    }
  }

  private toggleFlag(row: number, col: number): void {
    const nextState = this.engine.toggleFlag(this.gameState, row, col);
    if (nextState !== this.gameState) {
      this.gameState = nextState;
      HapticFeedback.toggleFlag();
    }
  }

  private pauseGame(): void {
    const nextState = this.engine.pause(this.gameState);
    if (nextState !== this.gameState) {
      this.timer.stop();
      this.gameState = nextState;
    }
  }

  private resumeGame(): void {
    const nextState = this.engine.resume(this.gameState);
    if (nextState === this.gameState) {
      return;
    }
    this.gameState = nextState;
    if (nextState.status === GameStatus.RUNNING) {
      this.timer.start();
    }
  }

  private async finishGame(status: GameStatus): Promise<void> {
    this.timer.stop();
    if (this.gameResultHandled) {
      return;
    }
    this.gameResultHandled = true;

    if (status === GameStatus.WON) {
      this.isNewBest = await RankManager.updateBestTime(
        this.gameState.config.difficulty,
        this.gameState.timeSeconds
      );
    }
  }

  private restart(): void {
    this.timer.reset();
    this.gameResultHandled = false;
    this.isNewBest = false;
    this.gameState = this.engine.restart(this.gameState);
  }

  private goBack(): void {
    this.timer.stop();
    router.back();
  }

  private returnHome(): void {
    this.timer.stop();
    router.clear();
    router.replaceUrl({ url: GameRoutes.HOME });
  }

  private canInteract(): boolean {
    return this.gameState.status === GameStatus.READY ||
      this.gameState.status === GameStatus.RUNNING;
  }

  private hasResult(): boolean {
    return this.gameState.status === GameStatus.WON ||
      this.gameState.status === GameStatus.LOST;
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      RadarBackground()

      Column({ space: 10 }) {
        Row() {
          GlassButton({
            label: '‹',
            type: GlassButtonType.ICON,
            buttonWidth: 42,
            buttonHeight: 42,
            onTap: () => this.goBack()
          })

          Column({ space: 2 }) {
            Text('MINE PULSE')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(MineTheme.TEXT)
            Text(this.gameState.status === GameStatus.PAUSED ? '雷区扫描暂停' : '雷区扫描中')
              .fontSize(12)
              .fontColor(MineTheme.PRIMARY)
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 12 })

          Blank()
        }
        .width('100%')

        // 将暂停和重开从狭窄标题栏中分离，全面屏和小屏设备上都能稳定显示。
        Row({ space: 10 }) {
          GlassButton({
            label: 'Ⅱ  暂停',
            type: GlassButtonType.SECONDARY,
            buttonWidth: '48%',
            buttonHeight: 42,
            disabled: !this.canInteract(),
            onTap: () => this.pauseGame()
          })

          GlassButton({
            label: '↻  重新开始',
            type: GlassButtonType.SECONDARY,
            buttonWidth: '48%',
            buttonHeight: 42,
            onTap: () => this.restart()
          })
        }
        .width('100%')

        GameHud({
          config: this.gameState.config,
          flagCount: this.gameState.flagCount,
          timeSeconds: this.gameState.timeSeconds
        })

        GameBoard({
          board: this.gameState.board,
          columnCount: this.gameState.config.cols,
          interactive: this.canInteract(),
          status: this.gameState.status,
          onOpen: (row: number, col: number) => this.openCell(row, col),
          onFlag: (row: number, col: number) => this.toggleFlag(row, col)
        })

        Text(this.gameState.isFirstClick ?
          '选择任意格开始，首次点击周围不会生成地雷' :
          '点击打开格子，长按插旗或取消旗帜')
          .width('100%')
          .fontSize(13)
          .fontColor(MineTheme.MUTED_TEXT)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height('100%')
      .padding({
        top: this.safeAreaTop + 8,
        left: 16,
        right: 16,
        bottom: this.safeAreaBottom + 6
      })

      if (this.gameState.status === GameStatus.PAUSED || this.hasResult()) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#A0000810')
      }

      if (this.gameState.status === GameStatus.PAUSED) {
        PauseDialog({
          config: this.gameState.config,
          timeSeconds: this.gameState.timeSeconds,
          onResume: () => this.resumeGame(),
          onRestart: () => this.restart(),
          onHome: () => this.returnHome()
        })
      }

      if (this.hasResult()) {
        ResultPanel({
          status: this.gameState.status,
          config: this.gameState.config,
          timeSeconds: this.gameState.timeSeconds,
          openedCount: this.gameState.openedCount,
          isNewBest: this.isNewBest,
          onRestart: () => this.restart(),
          onHome: () => this.returnHome()
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
