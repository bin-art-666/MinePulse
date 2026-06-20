import { TimeFormatter } from '../common/TimeFormatter';
import { DifficultyConfig } from '../models/Difficulty';
import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct GameHud {
  @Prop config: DifficultyConfig;
  @Prop flagCount: number;
  @Prop timeSeconds: number;

  @Builder
  private InfoItem(label: string, value: string, highlight: boolean = false): void {
    Column({ space: 2 }) {
      Text(value)
        .fontSize(highlight ? 16 : 14)
        .fontWeight(FontWeight.Bold)
        .fontColor(highlight ? MineTheme.PRIMARY : MineTheme.TEXT)
        .textShadow({ radius: highlight ? 9 : 0, color: '#7761E5FF' })
        .maxLines(1)
      Text(label)
        .fontSize(9)
        .fontColor(MineTheme.MUTED_TEXT)
        .maxLines(1)
    }
    .layoutWeight(1)
  }

  build() {
    Row() {
      this.InfoItem('难度', this.config.displayName.replace('模式', ''))
      this.InfoItem('用时', TimeFormatter.format(this.timeSeconds), true)
      this.InfoItem('地雷', this.config.mineCount.toString())
      this.InfoItem('旗帜', this.flagCount.toString())
      this.InfoItem('剩余', (this.config.mineCount - this.flagCount).toString(), true)
    }
    .width('100%')
    .padding({ top: 11, bottom: 11, left: 4, right: 4 })
    .backgroundColor(MineTheme.PANEL)
    .border({ width: 1, color: MineTheme.PANEL_BORDER })
    .borderRadius(MineTheme.RADIUS_MEDIUM)
    .shadow({ radius: 16, color: MineTheme.SHADOW_SOFT, offsetY: 6 })
  }
}
