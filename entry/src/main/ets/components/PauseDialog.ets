import { TimeFormatter } from '../common/TimeFormatter';
import { GlassButton, GlassButtonType } from './GlassButton';
import { GlassCard, GlassTone } from './GlassCard';
import { DifficultyConfig } from '../models/Difficulty';
import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct PauseDialog {
  @Prop config: DifficultyConfig;
  @Prop timeSeconds: number;
  onResume: () => void = () => {
  };
  onRestart: () => void = () => {
  };
  onHome: () => void = () => {
  };
  @State private visible: boolean = false;

  aboutToAppear(): void {
    setTimeout(() => this.visible = true, 10);
  }

  build() {
    Column() {
      GlassCard({ tone: GlassTone.ACCENT }) {
        Column({ space: 15 }) {
          Text('游戏已暂停')
            .fontSize(27)
            .fontWeight(FontWeight.Bold)
            .fontColor(MineTheme.PRIMARY)
            .textShadow({ radius: 12, color: '#7761E5FF' })

          Row() {
            Text(this.config.displayName)
              .fontColor(MineTheme.TEXT)
            Blank()
            Text(TimeFormatter.format(this.timeSeconds))
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(MineTheme.PRIMARY)
          }
          .width('100%')
          .padding(14)
          .backgroundColor(MineTheme.PANEL_SOFT)
          .border({ width: 1, color: MineTheme.PANEL_BORDER })
          .borderRadius(14)

          GlassButton({
            label: '继续游戏',
            type: GlassButtonType.PRIMARY,
            onTap: () => this.onResume()
          })
          GlassButton({ label: '重新开始', onTap: () => this.onRestart() })
          GlassButton({ label: '返回首页', onTap: () => this.onHome() })
        }
      }
    }
    .width('84%')
    .opacity(this.visible ? 1 : 0)
    .translate({ y: this.visible ? 0 : 22 })
    .animation({ duration: 180, curve: Curve.EaseOut })
  }
}
