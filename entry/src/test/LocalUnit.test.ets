import { describe, it, expect } from '@ohos/hypium';
import { BoardGenerator } from '../main/ets/engine/BoardGenerator';
import { MineEngine } from '../main/ets/engine/MineEngine';
import { RevealService } from '../main/ets/engine/RevealService';
import { CellModel } from '../main/ets/models/CellModel';
import { Difficulty, DifficultyConfig, DIFFICULTY_CONFIGS } from '../main/ets/models/Difficulty';
import { GameState, GameStatus } from '../main/ets/models/GameState';
import { TimeFormatter } from '../main/ets/common/TimeFormatter';
import { SettingManager } from '../main/ets/storage/SettingManager';

function countMines(state: GameState): number {
  let mineCount = 0;
  for (let row = 0; row < state.board.length; row++) {
    for (let col = 0; col < state.board[row].length; col++) {
      if (state.board[row][col].isMine) {
        mineCount++;
      }
    }
  }
  return mineCount;
}

function countNeighborMines(state: GameState, row: number, col: number): number {
  let mineCount = 0;
  for (let rowOffset = -1; rowOffset <= 1; rowOffset++) {
    for (let colOffset = -1; colOffset <= 1; colOffset++) {
      if (rowOffset === 0 && colOffset === 0) {
        continue;
      }
      const neighborRow = row + rowOffset;
      const neighborCol = col + colOffset;
      if (BoardGenerator.isInside(state.board, neighborRow, neighborCol) &&
        state.board[neighborRow][neighborCol].isMine) {
        mineCount++;
      }
    }
  }
  return mineCount;
}

function mineSignature(state: GameState): string {
  let signature = '';
  for (let row = 0; row < state.board.length; row++) {
    for (let col = 0; col < state.board[row].length; col++) {
      if (state.board[row][col].isMine) {
        signature += `${row}-${col}|`;
      }
    }
  }
  return signature;
}

export default function localUnitTest() {
  describe('MineEngine', () => {
    it('formatsTimeAndUsesDefaultSettings', 0, () => {
      expect(TimeFormatter.format(0)).assertEqual('00:00');
      expect(TimeFormatter.format(65)).assertEqual('01:05');
      expect(SettingManager.isVibrationEnabled()).assertTrue();
    });

    it('createsBoardsForAllDifficulties', 0, () => {
      const engine = new MineEngine(() => 0.5);
      for (let index = 0; index < DIFFICULTY_CONFIGS.length; index++) {
        const config = DIFFICULTY_CONFIGS[index];
        const state = engine.createGame(config);
        expect(state.board.length).assertEqual(config.rows);
        expect(state.board[0].length).assertEqual(config.cols);
        expect(state.status).assertEqual(GameStatus.READY);
        expect(countMines(state)).assertEqual(0);
        expect(state.minesGenerated).assertFalse();
      }
    });

    it('protectsFirstClickAreaAndCalculatesNumbers', 0, () => {
      const engine = new MineEngine(() => 0.25);
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);
      state = engine.openCell(state, 4, 4);

      expect(countMines(state)).assertEqual(state.config.mineCount);
      expect(state.minesGenerated).assertTrue();
      for (let row = 3; row <= 5; row++) {
        for (let col = 3; col <= 5; col++) {
          expect(state.board[row][col].isMine).assertFalse();
        }
      }

      for (let row = 0; row < state.config.rows; row++) {
        for (let col = 0; col < state.config.cols; col++) {
          if (!state.board[row][col].isMine) {
            expect(state.board[row][col].aroundMineCount)
              .assertEqual(countNeighborMines(state, row, col));
          }
        }
      }
    });

    it('generatesMinesOnlyOnce', 0, () => {
      let randomCallCount = 0;
      const engine = new MineEngine(() => {
        randomCallCount++;
        return 0.37;
      });
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);
      state = engine.openCell(state, 4, 4);

      const callsAfterFirstClick = randomCallCount;
      const firstSignature = mineSignature(state);
      let targetRow = -1;
      let targetCol = -1;
      for (let row = 0; row < state.config.rows; row++) {
        for (let col = 0; col < state.config.cols; col++) {
          const cell = state.board[row][col];
          if (!cell.isMine && !cell.isOpen) {
            targetRow = row;
            targetCol = col;
          }
        }
      }

      expect(targetRow >= 0).assertTrue();
      state = engine.openCell(state, targetRow, targetCol);
      expect(randomCallCount).assertEqual(callsAfterFirstClick);
      expect(mineSignature(state)).assertEqual(firstSignature);
      expect(state.minesGenerated).assertTrue();
    });

    it('opensNumberCellWithoutExpanding', 0, () => {
      const config = new DifficultyConfig(Difficulty.EASY, '数字测试', 3, 3, 1, '数字测试');
      const board = BoardGenerator.createEmptyBoard(config);
      board[0][0].isMine = true;
      BoardGenerator.calculateAroundMineCounts(board, config);

      const openedCount = RevealService.reveal(board, 0, 1);
      expect(board[0][1].aroundMineCount).assertEqual(1);
      expect(board[0][1].isOpen).assertTrue();
      expect(openedCount).assertEqual(1);
      expect(board[1][1].isOpen).assertFalse();
    });

    it('bfsOpensZerosAndBoundaryNumbersOnly', 0, () => {
      const config = new DifficultyConfig(Difficulty.EASY, 'BFS测试', 5, 5, 1, 'BFS测试');
      const board: CellModel[][] = BoardGenerator.createEmptyBoard(config);
      board[0][0].isMine = true;
      board[4][4].isFlagged = true;
      BoardGenerator.calculateAroundMineCounts(board, config);

      const openedCount = RevealService.reveal(board, 4, 3);
      expect(openedCount).assertEqual(23);
      expect(board[0][0].isOpen).assertFalse();
      expect(board[4][4].isOpen).assertFalse();
      expect(board[0][1].aroundMineCount).assertEqual(1);
      expect(board[0][1].isOpen).assertTrue();
      expect(board[3][3].aroundMineCount).assertEqual(0);
      expect(board[3][3].isOpen).assertTrue();
    });

    it('togglesFlagWithoutOpeningCell', 0, () => {
      const engine = new MineEngine(() => 0.5);
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);
      state = engine.toggleFlag(state, 0, 0);
      expect(state.board[0][0].isFlagged).assertTrue();
      expect(state.board[0][0].isOpen).assertFalse();
      expect(state.flagCount).assertEqual(1);

      state = engine.toggleFlag(state, 0, 0);
      expect(state.board[0][0].isFlagged).assertFalse();
      expect(state.flagCount).assertEqual(0);
    });

    it('doesNotOpenFlaggedCell', 0, () => {
      const engine = new MineEngine(() => 0.5);
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);
      state = engine.toggleFlag(state, 0, 0);

      const flaggedState = state;
      state = engine.openCell(state, 0, 0);
      expect(state).assertEqual(flaggedState);
      expect(state.board[0][0].isFlagged).assertTrue();
      expect(state.board[0][0].isOpen).assertFalse();
      expect(state.isFirstClick).assertTrue();
    });

    it('pausesAndResumesReadyGame', 0, () => {
      const engine = new MineEngine(() => 0.5);
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);
      state = engine.pause(state);
      expect(state.status).assertEqual(GameStatus.PAUSED);
      expect(state.timeSeconds).assertEqual(0);

      const pausedOpenState = engine.openCell(state, 0, 0);
      const pausedFlagState = engine.toggleFlag(state, 0, 0);
      expect(pausedOpenState).assertEqual(state);
      expect(pausedFlagState).assertEqual(state);

      state = engine.resume(state);
      expect(state.status).assertEqual(GameStatus.READY);
      expect(state.minesGenerated).assertFalse();
    });

    it('ticksOnlyWhileRunningAndResumesRunningGame', 0, () => {
      const engine = new MineEngine(() => 0.5);
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);

      expect(engine.tickTime(state)).assertEqual(state);
      state = engine.openCell(state, 4, 4);
      expect(state.status).assertEqual(GameStatus.RUNNING);

      state = engine.tickTime(state);
      state = engine.tickTime(state);
      expect(state.timeSeconds).assertEqual(2);

      state = engine.pause(state);
      expect(state.status).assertEqual(GameStatus.PAUSED);
      expect(engine.tickTime(state)).assertEqual(state);

      state = engine.resume(state);
      expect(state.status).assertEqual(GameStatus.RUNNING);
      expect(state.timeSeconds).assertEqual(2);
      expect(state.minesGenerated).assertTrue();
    });

    it('losesWhenOpeningMineAndLocksBoard', 0, () => {
      const engine = new MineEngine(() => 0.75);
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);
      state = engine.openCell(state, 4, 4);

      let mineRow = -1;
      let mineCol = -1;
      for (let row = 0; row < state.config.rows; row++) {
        for (let col = 0; col < state.config.cols; col++) {
          if (state.board[row][col].isMine) {
            mineRow = row;
            mineCol = col;
          }
        }
      }

      state = engine.openCell(state, mineRow, mineCol);
      expect(state.status).assertEqual(GameStatus.LOST);
      expect(state.board[mineRow][mineCol].isTriggeredMine).assertTrue();

      const lockedState = engine.toggleFlag(state, 0, 0);
      expect(lockedState).assertEqual(state);

      const lockedOpenState = engine.openCell(state, 0, 0);
      expect(lockedOpenState).assertEqual(state);
    });

    it('winsAfterAllSafeCellsAreOpened', 0, () => {
      const config = new DifficultyConfig(Difficulty.EASY, '测试', 4, 4, 1, '测试棋盘');
      const engine = new MineEngine(() => 0.5);
      let state = engine.createGame(config);
      state = engine.openCell(state, 0, 0);

      for (let row = 0; row < config.rows; row++) {
        for (let col = 0; col < config.cols; col++) {
          if (!state.board[row][col].isMine && !state.board[row][col].isOpen) {
            state = engine.openCell(state, row, col);
          }
        }
      }
      expect(state.status).assertEqual(GameStatus.WON);
      expect(state.openedCount).assertEqual(config.rows * config.cols - config.mineCount);

      const lockedOpenState = engine.openCell(state, 0, 0);
      const lockedFlagState = engine.toggleFlag(state, 0, 0);
      expect(lockedOpenState).assertEqual(state);
      expect(lockedFlagState).assertEqual(state);
    });

    it('restartResetsRuntimeState', 0, () => {
      const engine = new MineEngine(() => 0.5);
      let state = engine.createGame(DIFFICULTY_CONFIGS[0]);
      state = engine.toggleFlag(state, 0, 0);
      state = engine.toggleFlag(state, 0, 0);
      state = engine.openCell(state, 4, 4);
      state = engine.tickTime(state);
      state = engine.restart(state);

      expect(state.status).assertEqual(GameStatus.READY);
      expect(state.isFirstClick).assertTrue();
      expect(state.minesGenerated).assertFalse();
      expect(state.flagCount).assertEqual(0);
      expect(state.openedCount).assertEqual(0);
      expect(state.timeSeconds).assertEqual(0);
      expect(countMines(state)).assertEqual(0);
    });
  });
}
