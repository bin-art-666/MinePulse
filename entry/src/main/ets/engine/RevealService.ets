import { BoardGenerator } from './BoardGenerator';
import { CellModel } from '../models/CellModel';

class CellPosition {
  row: number;
  col: number;

  constructor(row: number, col: number) {
    this.row = row;
    this.col = col;
  }
}

export class RevealService {
  /**
   * 打开非地雷格：
   * 1. 数字格只打开当前格。
   * 2. 0 格使用 BFS 展开相连的 0 格，并打开边缘数字格。
   * 返回本次真正新打开的格子数量。
   */
  static reveal(board: CellModel[][], startRow: number, startCol: number): number {
    const startCell = board[startRow][startCol];
    if (startCell.isOpen || startCell.isFlagged || startCell.isMine) {
      return 0;
    }

    // 数字格只打开自身，不继续向周围扩展。
    if (startCell.aroundMineCount > 0) {
      startCell.isOpen = true;
      return 1;
    }

    return RevealService.revealEmptyAreaByBfs(board, startRow, startCol);
  }

  private static revealEmptyAreaByBfs(board: CellModel[][], startRow: number, startCol: number): number {
    let openedCount = 0;
    const queue: CellPosition[] = [new CellPosition(startRow, startCol)];
    const queued: boolean[][] = RevealService.createQueuedMap(board);
    queued[startRow][startCol] = true;
    let queueIndex = 0;

    while (queueIndex < queue.length) {
      const position = queue[queueIndex];
      queueIndex++;
      const cell = board[position.row][position.col];

      if (cell.isOpen || cell.isFlagged || cell.isMine) {
        continue;
      }

      cell.isOpen = true;
      openedCount++;

      // 数字格是 BFS 的边界：显示数字，但不再从它继续扩展。
      if (cell.aroundMineCount > 0) {
        continue;
      }

      for (let rowOffset = -1; rowOffset <= 1; rowOffset++) {
        for (let colOffset = -1; colOffset <= 1; colOffset++) {
          if (rowOffset === 0 && colOffset === 0) {
            continue;
          }

          const neighborRow = position.row + rowOffset;
          const neighborCol = position.col + colOffset;
          if (!BoardGenerator.isInside(board, neighborRow, neighborCol) ||
            queued[neighborRow][neighborCol]) {
            continue;
          }

          const neighbor = board[neighborRow][neighborCol];
          if (!neighbor.isOpen && !neighbor.isFlagged && !neighbor.isMine) {
            queued[neighborRow][neighborCol] = true;
            queue.push(new CellPosition(neighborRow, neighborCol));
          }
        }
      }
    }
    return openedCount;
  }

  private static createQueuedMap(board: CellModel[][]): boolean[][] {
    const queued: boolean[][] = [];
    for (let row = 0; row < board.length; row++) {
      const currentRow: boolean[] = [];
      for (let col = 0; col < board[row].length; col++) {
        currentRow.push(false);
      }
      queued.push(currentRow);
    }
    return queued;
  }
}
