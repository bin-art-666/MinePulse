import { GlassCard } from './GlassCard';
import { DifficultyConfig } from '../models/Difficulty';
import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct DifficultyCard {
  @Prop config: DifficultyConfig;
  @Prop accentColor: string = MineTheme.PRIMARY;
  onChoose: () => void = () => {
  };
  @State private pressed: boolean = false;

  build() {
    Stack() {
      GlassCard() {
        Row() {
          Column()
            .width(5)
            .height(58)
            .backgroundColor(this.accentColor)
            .borderRadius(5)
            .shadow({ radius: 12, color: this.accentColor + '77' })

          Column({ space: 6 }) {
            Text(this.config.displayName)
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(MineTheme.TEXT)
            Text(`${this.config.rows} × ${this.config.cols}  ·  ${this.config.mineCount} 个地雷`)
              .fontSize(14)
              .fontColor(this.accentColor)
            Text(this.config.description)
              .fontSize(12)
              .fontColor(MineTheme.MUTED_TEXT)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 14 })

          Text('›')
            .fontSize(34)
            .fontColor(this.accentColor)
        }
      }
    }
    .width('100%')
    .scale({ x: this.pressed ? 0.975 : 1, y: this.pressed ? 0.975 : 1 })
    .animation({ duration: 100, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressed = false;
      }
    })
    .onClick(() => this.onChoose())
  }
}
