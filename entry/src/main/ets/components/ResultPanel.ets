import { TimeFormatter } from '../common/TimeFormatter';
import { GlassButton, GlassButtonType } from './GlassButton';
import { GlassCard, GlassTone } from './GlassCard';
import { DifficultyConfig } from '../models/Difficulty';
import { GameStatus } from '../models/GameState';
import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct ResultPanel {
  @Prop status: GameStatus;
  @Prop config: DifficultyConfig;
  @Prop timeSeconds: number;
  @Prop openedCount: number;
  @Prop isNewBest: boolean;
  onRestart: () => void = () => {
  };
  onHome: () => void = () => {
  };
  @State private visible: boolean = false;

  aboutToAppear(): void {
    setTimeout(() => this.visible = true, 10);
  }

  private isWin(): boolean {
    return this.status === GameStatus.WON;
  }

  @Builder
  private ResultRow(label: string, value: string): void {
    Row() {
      Text(label).fontSize(13).fontColor(MineTheme.MUTED_TEXT)
      Blank()
      Text(value).fontSize(15).fontWeight(FontWeight.Bold).fontColor(MineTheme.TEXT)
    }
    .width('100%')
  }

  build() {
    Column() {
      GlassCard({
        tone: this.isWin() ? GlassTone.SUCCESS : GlassTone.DANGER
      }) {
        Column({ space: 15 }) {
          Text(this.isWin() ? '通关成功' : '游戏失败')
            .fontSize(27)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isWin() ? MineTheme.SUCCESS : MineTheme.DANGER)
            .textShadow({
              radius: 14,
              color: this.isWin() ? '#775EE6B1' : '#77FF6278'
            })

          if (this.isWin() && this.isNewBest) {
            Text('NEW RECORD · 新纪录')
              .padding({ left: 13, right: 13, top: 6, bottom: 6 })
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(MineTheme.BACKGROUND)
              .backgroundColor(MineTheme.SUCCESS)
              .borderRadius(18)
              .shadow({ radius: 14, color: '#885EE6B1' })
          }

          Column({ space: 10 }) {
            this.ResultRow('当前难度', this.config.displayName)
            this.ResultRow('本局用时', TimeFormatter.format(this.timeSeconds))
            if (!this.isWin()) {
              this.ResultRow('已打开格子', this.openedCount.toString())
            }
          }
          .width('100%')
          .padding(15)
          .backgroundColor(MineTheme.PANEL_SOFT)
          .border({ width: 1, color: MineTheme.PANEL_BORDER })
          .borderRadius(14)

          GlassButton({
            label: this.isWin() ? '再来一局' : '再试一次',
            type: GlassButtonType.PRIMARY,
            onTap: () => this.onRestart()
          })
          GlassButton({ label: '返回首页', onTap: () => this.onHome() })
        }
      }
    }
    .width('84%')
    .opacity(this.visible ? 1 : 0)
    .translate({ y: this.visible ? 0 : 22 })
    .animation({ duration: 190, curve: Curve.EaseOut })
  }
}
