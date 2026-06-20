import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct GameCell {
  @Prop isMine: boolean;
  @Prop isOpen: boolean;
  @Prop isFlagged: boolean;
  @Prop aroundMineCount: number;
  @Prop isTriggeredMine: boolean;
  @Prop compact: boolean = false;
  @Prop interactive: boolean = true;
  onOpen: () => void = () => {
  };
  onFlag: () => void = () => {
  };

  @State private isPressed: boolean = false;
  @State private revealOpacity: number = 1;
  @State private revealScale: number = 1;
  private longPressTimerId: number = -1;
  private touchStartX: number = 0;
  private touchStartY: number = 0;
  private isTouchActive: boolean = false;
  private isLongPressTriggered: boolean = false;
  private isTouchCancelled: boolean = false;

  aboutToAppear(): void {
    if (this.isOpen || this.isFlagged) {
      this.revealOpacity = 0.25;
      this.revealScale = 0.88;
      setTimeout(() => {
        this.revealOpacity = 1;
        this.revealScale = 1;
      }, 10);
    }
  }

  aboutToDisappear(): void {
    this.clearLongPressTimer();
  }

  private cellBackground(): string {
    if (this.isTriggeredMine) {
      return MineTheme.DANGER;
    }
    if (this.isMine && this.isOpen) {
      return '#A8401D2C';
    }
    if (this.isFlagged && !this.isOpen) {
      return '#B35B3B22';
    }
    if (this.isPressed) {
      return '#D0315A73';
    }
    return this.isOpen ? MineTheme.OPEN_CELL : MineTheme.CLOSED_CELL;
  }

  private cellText(): string {
    if (this.isFlagged && !this.isOpen) {
      return '⚑';
    }
    if (!this.isOpen) {
      return '';
    }
    if (this.isMine) {
      return '●';
    }
    return this.aroundMineCount > 0 ? this.aroundMineCount.toString() : '';
  }

  private textColor(): string {
    if (this.isFlagged && !this.isOpen) {
      return '#FFD08A';
    }
    if (this.isMine) {
      return this.isTriggeredMine ? '#FFFFFF' : MineTheme.DANGER;
    }
    return MineTheme.numberColor(this.aroundMineCount);
  }

  private cellBorderWidth(): number {
    if (this.isFlagged && !this.isOpen) {
      return 1.5;
    }
    return this.isOpen ? 0.5 : 1;
  }

  private cellBorderColor(): string {
    if (this.isFlagged && !this.isOpen) {
      return MineTheme.FLAG;
    }
    if (this.isPressed) {
      return MineTheme.PRIMARY;
    }
    if (this.isTriggeredMine) {
      return '#FFFFA0AE';
    }
    return this.isOpen ? '#304B6175' : MineTheme.PANEL_BORDER;
  }

  private glowColor(): string {
    if (this.isTriggeredMine || (this.isMine && this.isOpen)) {
      return '#99FF405D';
    }
    if (this.isFlagged && !this.isOpen) {
      return '#66FFB45B';
    }
    if (this.isOpen && this.aroundMineCount > 0) {
      return MineTheme.numberColor(this.aroundMineCount) + '55';
    }
    return '#22000000';
  }

  private handleTouch(event: TouchEvent): void {
    if (!this.interactive || this.isOpen) {
      return;
    }
    if (event.type === TouchType.Down) {
      this.handleTouchDown(event);
    } else if (event.type === TouchType.Move) {
      this.handleTouchMove(event);
    } else if (event.type === TouchType.Up) {
      this.handleTouchUp();
    } else if (event.type === TouchType.Cancel) {
      this.cancelTouch();
    }
  }

  private handleTouchDown(event: TouchEvent): void {
    if (event.touches.length === 0) {
      return;
    }
    this.clearLongPressTimer();
    this.touchStartX = event.touches[0].windowX;
    this.touchStartY = event.touches[0].windowY;
    this.isTouchActive = true;
    this.isLongPressTriggered = false;
    this.isTouchCancelled = false;
    this.isPressed = true;

    this.longPressTimerId = setTimeout(() => {
      if (!this.isTouchActive || this.isTouchCancelled) {
        return;
      }
      this.isLongPressTriggered = true;
      this.isPressed = false;
      this.longPressTimerId = -1;
      this.onFlag();
    }, 420);
  }

  private handleTouchMove(event: TouchEvent): void {
    if (!this.isTouchActive || event.touches.length === 0) {
      return;
    }
    const deltaX = Math.abs(event.touches[0].windowX - this.touchStartX);
    const deltaY = Math.abs(event.touches[0].windowY - this.touchStartY);
    if (Math.max(deltaX, deltaY) > 10) {
      this.cancelTouch();
    }
  }

  private handleTouchUp(): void {
    if (!this.isTouchActive) {
      return;
    }
    const shouldOpen = !this.isLongPressTriggered && !this.isTouchCancelled;
    this.clearLongPressTimer();
    this.isTouchActive = false;
    this.isPressed = false;
    if (shouldOpen) {
      this.onOpen();
    }
  }

  private cancelTouch(): void {
    this.clearLongPressTimer();
    this.isTouchActive = false;
    this.isTouchCancelled = true;
    this.isPressed = false;
  }

  private clearLongPressTimer(): void {
    if (this.longPressTimerId >= 0) {
      clearTimeout(this.longPressTimerId);
      this.longPressTimerId = -1;
    }
  }

  build() {
    Text(this.cellText())
      .width('100%')
      .height('100%')
      .textAlign(TextAlign.Center)
      .fontSize(this.compact ? 12 : 17)
      .fontWeight(FontWeight.Bold)
      .fontColor(this.textColor())
      .textShadow({ radius: this.isOpen ? 8 : 3, color: this.glowColor() })
      .backgroundColor(this.cellBackground())
      .border({ width: this.cellBorderWidth(), color: this.cellBorderColor() })
      .borderRadius(this.compact ? 5 : 8)
      .shadow({
        radius: this.compact ? 2 : 6,
        color: this.glowColor()
      })
      .scale({
        x: this.isPressed ? 0.91 : this.revealScale,
        y: this.isPressed ? 0.91 : this.revealScale
      })
      .opacity(this.revealOpacity)
      .animation({ duration: 140, curve: Curve.EaseOut })
      .onTouch((event: TouchEvent) => this.handleTouch(event))
  }
}
