import { GameState } from '../models/GameState';

export class GameChecker {
  static isWon(state: GameState): boolean {
    const safeCellCount = state.config.rows * state.config.cols - state.config.mineCount;
    return state.openedCount === safeCellCount;
  }
}
