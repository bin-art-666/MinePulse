import { MineTheme } from '../theme/ThemeConfig';

export enum GlassTone {
  NORMAL = 'normal',
  ACCENT = 'accent',
  DANGER = 'danger',
  SUCCESS = 'success'
}

@Component
export struct GlassCard {
  @Prop tone: GlassTone = GlassTone.NORMAL;
  @Prop cardPadding: number = MineTheme.CARD_PADDING;
  @Prop cardRadius: number = MineTheme.RADIUS_LARGE;
  @BuilderParam content: () => void = this.defaultContent;

  @Builder
  private defaultContent(): void {
  }

  private cardBorderColor(): string {
    if (this.tone === GlassTone.DANGER) {
      return '#99FF6278';
    }
    if (this.tone === GlassTone.SUCCESS) {
      return '#995EE6B1';
    }
    if (this.tone === GlassTone.ACCENT) {
      return MineTheme.PRIMARY;
    }
    return MineTheme.PANEL_BORDER;
  }

  private cardShadowColor(): string {
    if (this.tone === GlassTone.DANGER) {
      return '#55FF405D';
    }
    if (this.tone === GlassTone.SUCCESS) {
      return '#445EE6B1';
    }
    if (this.tone === GlassTone.ACCENT) {
      return '#4461E5FF';
    }
    return MineTheme.SHADOW_SOFT;
  }

  build() {
    Column() {
      this.content()
    }
    .width('100%')
    .padding(this.cardPadding)
    .backgroundColor(MineTheme.PANEL)
    .border({ width: 1, color: this.cardBorderColor() })
    .borderRadius(this.cardRadius)
    .shadow({ radius: 22, color: this.cardShadowColor(), offsetY: 8 })
  }
}
