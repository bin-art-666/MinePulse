import { CellModel } from './CellModel';
import { DifficultyConfig } from './Difficulty';

export enum GameStatus {
  READY = 'ready',
  RUNNING = 'running',
  PAUSED = 'paused',
  WON = 'won',
  LOST = 'lost'
}

export class GameState {
  board: CellModel[][];
  config: DifficultyConfig;
  status: GameStatus;
  isFirstClick: boolean;
  minesGenerated: boolean;
  openedCount: number;
  flagCount: number;
  timeSeconds: number;

  constructor(board: CellModel[][], config: DifficultyConfig) {
    this.board = board;
    this.config = config;
    this.status = GameStatus.READY;
    this.isFirstClick = true;
    this.minesGenerated = false;
    this.openedCount = 0;
    this.flagCount = 0;
    this.timeSeconds = 0;
  }

  /**
   * ArkUI 页面通过重新赋值 GameState 刷新。
   * 因此每次游戏操作前都深拷贝棋盘，不直接修改页面持有的旧状态。
   */
  clone(): GameState {
    const board: CellModel[][] = [];
    for (let row = 0; row < this.board.length; row++) {
      const newRow: CellModel[] = [];
      for (let col = 0; col < this.board[row].length; col++) {
        newRow.push(this.board[row][col].clone());
      }
      board.push(newRow);
    }

    const state = new GameState(board, this.config);
    state.status = this.status;
    state.isFirstClick = this.isFirstClick;
    state.minesGenerated = this.minesGenerated;
    state.openedCount = this.openedCount;
    state.flagCount = this.flagCount;
    state.timeSeconds = this.timeSeconds;
    return state;
  }
}
