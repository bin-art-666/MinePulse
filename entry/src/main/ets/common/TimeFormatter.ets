export class TimeFormatter {
  static format(totalSeconds: number): string {
    const safeSeconds = Math.max(0, Math.floor(totalSeconds));
    const minutes = Math.floor(safeSeconds / 60);
    const seconds = safeSeconds % 60;
    return `${TimeFormatter.twoDigits(minutes)}:${TimeFormatter.twoDigits(seconds)}`;
  }

  private static twoDigits(value: number): string {
    return value < 10 ? `0${value}` : value.toString();
  }
}
