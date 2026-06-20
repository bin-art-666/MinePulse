import { GlassButton, GlassButtonType } from './GlassButton';
import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct PageHeader {
  @Prop title: string;
  @Prop subtitle: string = '';
  onBack: () => void = () => {
  };

  build() {
    Row() {
      GlassButton({
        label: '‹',
        type: GlassButtonType.ICON,
        buttonWidth: 44,
        buttonHeight: 44,
        onTap: () => this.onBack()
      })

      Column({ space: 3 }) {
        Text(this.title)
          .fontSize(27)
          .fontWeight(FontWeight.Bold)
          .fontColor(MineTheme.TEXT)
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(12)
            .fontColor(MineTheme.MUTED_TEXT)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 14 })
      .layoutWeight(1)
    }
    .width('100%')
  }
}
