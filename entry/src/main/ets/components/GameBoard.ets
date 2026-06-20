import { CellModel } from '../models/CellModel';
import { GameStatus } from '../models/GameState';
import { GameCell } from './GameCell';
import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct GameBoard {
  @Prop board: CellModel[][];
  @Prop columnCount: number;
  @Prop interactive: boolean = true;
  @Prop status: GameStatus;
  onOpen: (row: number, col: number) => void = () => {
  };
  onFlag: (row: number, col: number) => void = () => {
  };

  private allCells(): CellModel[] {
    const cells: CellModel[] = [];
    for (let row = 0; row < this.board.length; row++) {
      for (let col = 0; col < this.board[row].length; col++) {
        cells.push(this.board[row][col]);
      }
    }
    return cells;
  }

  private gap(): number {
    return this.columnCount >= 16 ? 1.5 : (this.columnCount >= 12 ? 2 : 3);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Grid() {
        ForEach(this.allCells(), (cell: CellModel) => {
          GridItem() {
            GameCell({
              isMine: cell.isMine,
              isOpen: cell.isOpen,
              isFlagged: cell.isFlagged,
              aroundMineCount: cell.aroundMineCount,
              isTriggeredMine: cell.isTriggeredMine,
              compact: this.columnCount >= 16,
              interactive: this.interactive,
              onOpen: () => this.onOpen(cell.row, cell.col),
              onFlag: () => this.onFlag(cell.row, cell.col)
            })
          }
        }, (cell: CellModel) =>
          `${cell.row}-${cell.col}-${cell.isMine ? 1 : 0}-${cell.isOpen ? 1 : 0}-` +
          `${cell.isFlagged ? 1 : 0}-${cell.aroundMineCount}-${cell.isTriggeredMine ? 1 : 0}`)
      }
      .columnsTemplate(`repeat(${this.columnCount}, 1fr)`)
      .rowsTemplate(`repeat(${this.board.length}, 1fr)`)
      .columnsGap(this.gap())
      .rowsGap(this.gap())
      .width('100%')
      .height('100%')
      .padding(this.columnCount >= 16 ? 6 : 9)

      if (this.status === GameStatus.LOST) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(MineTheme.DANGER_SOFT)
          .borderRadius(24)
          .opacity(0.28)
      }

      if (this.status === GameStatus.WON) {
        Column()
          .width('88%')
          .height(3)
          .backgroundColor(MineTheme.SECONDARY)
          .shadow({ radius: 18, color: '#AA5EE6B1' })
          .opacity(0.8)
      }
    }
    .width('100%')
    .aspectRatio(1)
    .backgroundColor(MineTheme.PANEL_STRONG)
    .border({ width: 1, color: MineTheme.PANEL_HIGHLIGHT })
    .borderRadius(25)
    .shadow({ radius: 30, color: '#6631BDE0', offsetY: 10 })
  }
}
