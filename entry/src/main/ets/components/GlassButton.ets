import { MineTheme } from '../theme/ThemeConfig';

export enum GlassButtonType {
  PRIMARY = 'primary',
  SECONDARY = 'secondary',
  DANGER = 'danger',
  ICON = 'icon'
}

@Component
export struct GlassButton {
  @Prop label: string;
  @Prop type: GlassButtonType = GlassButtonType.SECONDARY;
  @Prop buttonHeight: number = 50;
  @Prop buttonWidth: string | number = '100%';
  @Prop disabled: boolean = false;
  onTap: () => void = () => {
  };
  @State private pressed: boolean = false;

  private buttonBackgroundColor(): string {
    if (this.type === GlassButtonType.PRIMARY) {
      return MineTheme.PRIMARY;
    }
    if (this.type === GlassButtonType.DANGER) {
      return '#55FF405D';
    }
    return this.pressed ? '#D02B4D63' : MineTheme.PANEL_SOFT;
  }

  private fontColor(): string {
    return this.type === GlassButtonType.PRIMARY ? MineTheme.BACKGROUND : MineTheme.TEXT;
  }

  private buttonBorderColor(): string {
    if (this.type === GlassButtonType.PRIMARY) {
      return MineTheme.PRIMARY;
    }
    if (this.type === GlassButtonType.DANGER) {
      return MineTheme.DANGER;
    }
    return this.pressed ? MineTheme.PRIMARY : MineTheme.PANEL_BORDER;
  }

  private handleTouch(event: TouchEvent): void {
    if (this.disabled) {
      return;
    }
    if (event.type === TouchType.Down) {
      this.pressed = true;
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      this.pressed = false;
    }
  }

  build() {
    Button(this.label)
      .width(this.buttonWidth)
      .height(this.buttonHeight)
      .fontSize(this.type === GlassButtonType.ICON ? 21 : 16)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.fontColor())
      .backgroundColor(this.buttonBackgroundColor())
      .border({ width: 1, color: this.buttonBorderColor() })
      .borderRadius(this.type === GlassButtonType.ICON ? 14 : MineTheme.RADIUS_MEDIUM)
      .shadow({
        radius: this.type === GlassButtonType.PRIMARY ? 18 : 8,
        color: this.type === GlassButtonType.PRIMARY ? '#5561E5FF' : MineTheme.SHADOW_SOFT
      })
      .scale({ x: this.pressed ? 0.96 : 1, y: this.pressed ? 0.96 : 1 })
      .opacity(this.disabled ? 0.45 : 1)
      .animation({ duration: 100, curve: Curve.EaseOut })
      .enabled(!this.disabled)
      .onTouch((event: TouchEvent) => this.handleTouch(event))
      .onClick(() => this.onTap())
  }
}
