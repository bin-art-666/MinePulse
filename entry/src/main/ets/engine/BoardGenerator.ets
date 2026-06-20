import { CellModel } from '../models/CellModel';
import { DifficultyConfig } from '../models/Difficulty';

export type RandomProvider = () => number;

export class BoardGenerator {
  static createEmptyBoard(config: DifficultyConfig): CellModel[][] {
    const board: CellModel[][] = [];
    for (let row = 0; row < config.rows; row++) {
      const currentRow: CellModel[] = [];
      for (let col = 0; col < config.cols; col++) {
        currentRow.push(new CellModel(row, col));
      }
      board.push(currentRow);
    }
    return board;
  }

  /**
   * 首次点击后才布雷，并排除点击格周围的 3×3 区域。
   */
  static placeMines(
    board: CellModel[][],
    config: DifficultyConfig,
    firstRow: number,
    firstCol: number,
    randomProvider: RandomProvider
  ): void {
    const candidates: CellModel[] = [];
    for (let row = 0; row < config.rows; row++) {
      for (let col = 0; col < config.cols; col++) {
        const insideSafeArea = Math.abs(row - firstRow) <= 1 && Math.abs(col - firstCol) <= 1;
        if (!insideSafeArea) {
          candidates.push(board[row][col]);
        }
      }
    }

    if (candidates.length < config.mineCount) {
      throw new Error('安全区域过大，剩余格子不足以放置全部地雷');
    }

    // Fisher-Yates 洗牌后取前 mineCount 个位置，确保不会重复布雷。
    for (let index = candidates.length - 1; index > 0; index--) {
      const randomIndex = Math.floor(randomProvider() * (index + 1));
      const temporary = candidates[index];
      candidates[index] = candidates[randomIndex];
      candidates[randomIndex] = temporary;
    }

    for (let index = 0; index < config.mineCount; index++) {
      candidates[index].isMine = true;
    }
    BoardGenerator.calculateAroundMineCounts(board, config);
  }

  static calculateAroundMineCounts(board: CellModel[][], config: DifficultyConfig): void {
    for (let row = 0; row < config.rows; row++) {
      for (let col = 0; col < config.cols; col++) {
        const cell = board[row][col];
        // 每次全盘计算前先清零，防止旧数字残留。
        cell.aroundMineCount = 0;
        if (cell.isMine) {
          continue;
        }

        let mineCount = 0;
        for (let rowOffset = -1; rowOffset <= 1; rowOffset++) {
          for (let colOffset = -1; colOffset <= 1; colOffset++) {
            if (rowOffset === 0 && colOffset === 0) {
              continue;
            }
            const neighborRow = row + rowOffset;
            const neighborCol = col + colOffset;
            if (BoardGenerator.isInside(board, neighborRow, neighborCol) &&
              board[neighborRow][neighborCol].isMine) {
              mineCount++;
            }
          }
        }
        cell.aroundMineCount = mineCount;
      }
    }
  }

  static isInside(board: CellModel[][], row: number, col: number): boolean {
    return row >= 0 && row < board.length && col >= 0 && col < board[0].length;
  }
}
