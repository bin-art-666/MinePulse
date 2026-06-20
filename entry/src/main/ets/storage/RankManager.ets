import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { Difficulty } from '../models/Difficulty';

export class BestTimeSnapshot {
  easy: number = -1;
  normal: number = -1;
  hard: number = -1;
}

/**
 * 每个难度只保存一个最佳通关时间。
 * -1 表示尚无记录，0 仍然是合法成绩。
 */
export class RankManager {
  private static store: preferences.Preferences | null = null;
  private static readonly FILE_NAME: string = 'mine_pulse_preferences';
  private static readonly EASY_KEY: string = 'easyBestTime';
  private static readonly NORMAL_KEY: string = 'normalBestTime';
  private static readonly HARD_KEY: string = 'hardBestTime';
  private static cache: BestTimeSnapshot = new BestTimeSnapshot();

  static async init(context: common.Context): Promise<void> {
    try {
      if (RankManager.store === null) {
        RankManager.store = await preferences.getPreferences(context, RankManager.FILE_NAME);
      }
      RankManager.refreshCache();
    } catch (_) {
      RankManager.store = null;
      RankManager.cache = new BestTimeSnapshot();
    }
  }

  static getBestTime(difficulty: Difficulty): number {
    if (difficulty === Difficulty.EASY) {
      return RankManager.cache.easy;
    }
    if (difficulty === Difficulty.NORMAL) {
      return RankManager.cache.normal;
    }
    return RankManager.cache.hard;
  }

  static getAllBestTimes(): BestTimeSnapshot {
    RankManager.refreshCache();
    const snapshot = new BestTimeSnapshot();
    snapshot.easy = RankManager.cache.easy;
    snapshot.normal = RankManager.cache.normal;
    snapshot.hard = RankManager.cache.hard;
    return snapshot;
  }

  static async updateBestTime(difficulty: Difficulty, seconds: number): Promise<boolean> {
    if (RankManager.store === null || seconds < 0) {
      return false;
    }

    const oldBest = RankManager.getBestTime(difficulty);
    if (oldBest >= 0 && seconds >= oldBest) {
      return false;
    }

    try {
      RankManager.store.putSync(RankManager.keyFor(difficulty), seconds);
      await RankManager.store.flush();
      RankManager.setCachedTime(difficulty, seconds);
      return true;
    } catch (_) {
      return false;
    }
  }

  static async clearBestTimes(): Promise<void> {
    RankManager.cache = new BestTimeSnapshot();
    if (RankManager.store === null) {
      return;
    }
    try {
      RankManager.store.putSync(RankManager.EASY_KEY, -1);
      RankManager.store.putSync(RankManager.NORMAL_KEY, -1);
      RankManager.store.putSync(RankManager.HARD_KEY, -1);
      await RankManager.store.flush();
    } catch (_) {
      // 清空失败时缓存仍按无记录展示，下次启动重新读取真实数据。
    }
  }

  private static refreshCache(): void {
    RankManager.cache.easy = RankManager.readNumber(RankManager.EASY_KEY);
    RankManager.cache.normal = RankManager.readNumber(RankManager.NORMAL_KEY);
    RankManager.cache.hard = RankManager.readNumber(RankManager.HARD_KEY);
  }

  private static readNumber(key: string): number {
    try {
      return Number(RankManager.store?.getSync(key, -1) ?? -1);
    } catch (_) {
      return -1;
    }
  }

  private static keyFor(difficulty: Difficulty): string {
    if (difficulty === Difficulty.EASY) {
      return RankManager.EASY_KEY;
    }
    if (difficulty === Difficulty.NORMAL) {
      return RankManager.NORMAL_KEY;
    }
    return RankManager.HARD_KEY;
  }

  private static setCachedTime(difficulty: Difficulty, seconds: number): void {
    if (difficulty === Difficulty.EASY) {
      RankManager.cache.easy = seconds;
    } else if (difficulty === Difficulty.NORMAL) {
      RankManager.cache.normal = seconds;
    } else {
      RankManager.cache.hard = seconds;
    }
  }
}
