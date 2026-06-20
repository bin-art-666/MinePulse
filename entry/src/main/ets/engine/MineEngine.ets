import { BoardGenerator, RandomProvider } from './BoardGenerator';
import { GameChecker } from './GameChecker';
import { RevealService } from './RevealService';
import { DifficultyConfig } from '../models/Difficulty';
import { GameState, GameStatus } from '../models/GameState';

export class MineEngine {
  private randomProvider: RandomProvider;

  constructor(randomProvider: RandomProvider = Math.random) {
    this.randomProvider = randomProvider;
  }

  createGame(config: DifficultyConfig): GameState {
    return new GameState(BoardGenerator.createEmptyBoard(config), config);
  }

  openCell(sourceState: GameState, row: number, col: number): GameState {
    if (!this.canOperate(sourceState) || !BoardGenerator.isInside(sourceState.board, row, col)) {
      return sourceState;
    }

    const sourceCell = sourceState.board[row][col];
    if (sourceCell.isOpen || sourceCell.isFlagged) {
      return sourceState;
    }

    const state = sourceState.clone();
    // 地雷只能在第一次有效开格时生成一次，后续点击始终复用同一棋盘。
    if (!state.minesGenerated) {
      BoardGenerator.placeMines(
        state.board,
        state.config,
        row,
        col,
        this.randomProvider
      );
      state.minesGenerated = true;
      state.isFirstClick = false;
      state.status = GameStatus.RUNNING;
    }

    const cell = state.board[row][col];
    if (cell.isMine) {
      cell.isTriggeredMine = true;
      this.revealAllMines(state);
      state.status = GameStatus.LOST;
      return state;
    }

    state.openedCount += RevealService.reveal(state.board, row, col);
    if (GameChecker.isWon(state)) {
      state.status = GameStatus.WON;
    }
    return state;
  }

  toggleFlag(sourceState: GameState, row: number, col: number): GameState {
    if (!this.canOperate(sourceState) || !BoardGenerator.isInside(sourceState.board, row, col)) {
      return sourceState;
    }

    const sourceCell = sourceState.board[row][col];
    if (sourceCell.isOpen) {
      return sourceState;
    }

    const state = sourceState.clone();
    const cell = state.board[row][col];
    cell.isFlagged = !cell.isFlagged;
    state.flagCount += cell.isFlagged ? 1 : -1;
    return state;
  }

  restart(sourceState: GameState): GameState {
    return this.createGame(sourceState.config);
  }

  pause(sourceState: GameState): GameState {
    if (sourceState.status !== GameStatus.READY && sourceState.status !== GameStatus.RUNNING) {
      return sourceState;
    }
    const state = sourceState.clone();
    state.status = GameStatus.PAUSED;
    return state;
  }

  resume(sourceState: GameState): GameState {
    if (sourceState.status !== GameStatus.PAUSED) {
      return sourceState;
    }
    const state = sourceState.clone();
    state.status = state.minesGenerated ? GameStatus.RUNNING : GameStatus.READY;
    return state;
  }

  tickTime(sourceState: GameState): GameState {
    if (sourceState.status !== GameStatus.RUNNING) {
      return sourceState;
    }
    const state = sourceState.clone();
    state.timeSeconds++;
    return state;
  }

  private canOperate(state: GameState): boolean {
    return state.status === GameStatus.READY || state.status === GameStatus.RUNNING;
  }

  private revealAllMines(state: GameState): void {
    for (let row = 0; row < state.board.length; row++) {
      for (let col = 0; col < state.board[row].length; col++) {
        if (state.board[row][col].isMine) {
          state.board[row][col].isOpen = true;
        }
      }
    }
  }
}
