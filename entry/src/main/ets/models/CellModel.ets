/**
 * 棋盘中的单个格子。
 * 使用 class 而不是临时对象，方便初学者明确每个字段的含义。
 */
export class CellModel {
  row: number;
  col: number;
  isMine: boolean;
  isOpen: boolean;
  isFlagged: boolean;
  aroundMineCount: number;
  isTriggeredMine: boolean;

  constructor(row: number, col: number) {
    this.row = row;
    this.col = col;
    this.isMine = false;
    this.isOpen = false;
    this.isFlagged = false;
    this.aroundMineCount = 0;
    this.isTriggeredMine = false;
  }

  clone(): CellModel {
    const cell = new CellModel(this.row, this.col);
    cell.isMine = this.isMine;
    cell.isOpen = this.isOpen;
    cell.isFlagged = this.isFlagged;
    cell.aroundMineCount = this.aroundMineCount;
    cell.isTriggeredMine = this.isTriggeredMine;
    return cell;
  }
}
