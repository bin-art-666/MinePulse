/**
 * 游戏页使用的单实例计时器。
 * 每次 start 前都会清理旧任务，避免重复启动多个计时器。
 */
export class GameTimer {
  private timerId: number = -1;
  private running: boolean = false;
  private generation: number = 0;
  private onTick: () => void;

  constructor(onTick: () => void) {
    this.onTick = onTick;
  }

  start(): void {
    this.stop();
    this.running = true;
    this.generation++;
    this.scheduleNextTick(this.generation);
  }

  stop(): void {
    this.running = false;
    this.generation++;
    if (this.timerId >= 0) {
      clearTimeout(this.timerId);
      this.timerId = -1;
    }
  }

  reset(): void {
    this.stop();
  }

  private scheduleNextTick(generation: number): void {
    if (!this.running || generation !== this.generation) {
      return;
    }
    this.timerId = setTimeout(() => {
      this.timerId = -1;
      if (!this.running || generation !== this.generation) {
        return;
      }
      this.onTick();
      this.scheduleNextTick(generation);
    }, 1000);
  }
}
