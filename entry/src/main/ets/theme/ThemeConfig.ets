/**
 * Mine Pulse 的统一视觉令牌。
 * 页面和组件只引用这里的颜色、圆角与阴影，避免散落硬编码。
 */
export class MineTheme {
  static readonly BACKGROUND: string = '#050A16';
  static readonly BACKGROUND_MIDDLE: string = '#081827';
  static readonly BACKGROUND_GLOW: string = '#0E4964';
  static readonly BACKGROUND_PURPLE: string = '#38216B';
  static readonly PANEL: string = '#B3152B3D';
  static readonly PANEL_STRONG: string = '#E0183044';
  static readonly PANEL_SOFT: string = '#781A3347';
  static readonly PANEL_BORDER: string = '#706BE9FF';
  static readonly PANEL_HIGHLIGHT: string = '#A6DFF8FF';
  static readonly PRIMARY: string = '#61E5FF';
  static readonly PRIMARY_DARK: string = '#168CA8';
  static readonly SECONDARY: string = '#5EF0BD';
  static readonly TEXT: string = '#F5FBFF';
  static readonly MUTED_TEXT: string = '#9DB4C8';
  static readonly CLOSED_CELL: string = '#D0224057';
  static readonly OPEN_CELL: string = '#7A091927';
  static readonly FLAG: string = '#FFB45B';
  static readonly DANGER: string = '#FF6278';
  static readonly DANGER_SOFT: string = '#66FF405D';
  static readonly SUCCESS: string = '#5EE6B1';
  static readonly SUCCESS_SOFT: string = '#665EE6B1';
  static readonly SCAN_LINE: string = '#7061E5FF';
  static readonly SHADOW: string = '#88000000';
  static readonly SHADOW_SOFT: string = '#44000000';

  static readonly RADIUS_SMALL: number = 12;
  static readonly RADIUS_MEDIUM: number = 18;
  static readonly RADIUS_LARGE: number = 26;
  static readonly CARD_PADDING: number = 20;

  static numberColor(value: number): string {
    const colors: string[] = [
      MineTheme.TEXT,
      '#72CEFF',
      '#5EE6B1',
      '#F6D86F',
      '#FFAA5B',
      '#FF6378',
      '#C48AFF',
      '#FF7DBD',
      '#FFFFFF'
    ];
    return value >= 1 && value <= 8 ? colors[value] : MineTheme.TEXT;
  }
}
