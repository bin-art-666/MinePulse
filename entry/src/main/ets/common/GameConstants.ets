export class GameRouteParams {
  difficulty: string = 'easy';
}

export class GameRoutes {
  static readonly HOME: string = 'pages/Index';
  static readonly DIFFICULTY: string = 'pages/DifficultyPage';
  static readonly GAME: string = 'pages/GamePage';
  static readonly RANK: string = 'pages/RankPage';
  static readonly SETTINGS: string = 'pages/SettingPage';
  static readonly ABOUT: string = 'pages/AboutPage';
}
