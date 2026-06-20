export enum Difficulty {
  EASY = 'easy',
  NORMAL = 'normal',
  HARD = 'hard'
}

export class DifficultyConfig {
  difficulty: Difficulty;
  displayName: string;
  rows: number;
  cols: number;
  mineCount: number;
  description: string;

  constructor(
    difficulty: Difficulty,
    displayName: string,
    rows: number,
    cols: number,
    mineCount: number,
    description: string
  ) {
    this.difficulty = difficulty;
    this.displayName = displayName;
    this.rows = rows;
    this.cols = cols;
    this.mineCount = mineCount;
    this.description = description;
  }
}

export const DIFFICULTY_CONFIGS: DifficultyConfig[] = [
  new DifficultyConfig(Difficulty.EASY, '简单模式', 9, 9, 10, '适合热身'),
  new DifficultyConfig(Difficulty.NORMAL, '普通模式', 12, 12, 25, '标准挑战'),
  new DifficultyConfig(Difficulty.HARD, '困难模式', 16, 16, 45, '谨慎推理')
];

export function getDifficultyConfig(value: string): DifficultyConfig {
  for (let index = 0; index < DIFFICULTY_CONFIGS.length; index++) {
    if (DIFFICULTY_CONFIGS[index].difficulty === value) {
      return DIFFICULTY_CONFIGS[index];
    }
  }
  return DIFFICULTY_CONFIGS[0];
}
