# Mine Pulse（雷影脉冲）

使用 HarmonyOS、ArkTS 和 ArkUI 开发的扫雷小游戏 MVP。

## 第一阶段功能

- 首页、难度选择页、游戏页
- 简单 9×9 / 10 雷
- 普通 12×12 / 25 雷
- 困难 16×16 / 45 雷
- 点击打开格子
- 长按插旗或取消旗帜
- 首次点击周围 3×3 区域安全
- BFS 自动展开空白区域
- 踩雷失败、清空安全格胜利
- 保持当前难度重新开始
- 首次开格后开始计时，支持暂停与继续
- 胜利/失败完整结算面板
- 按难度保存本地最佳时间
- 首页排行榜展示三个难度的最佳成绩
- 液态玻璃卡片、按钮、HUD 与结算浮层
- 深色雷达背景、数字分级颜色及轻量格子动画
- 设置页支持振动开关与清空排行榜
- 关于页展示版本与 HarmonyOS 技术栈

多主题、粒子效果和按距离展开动画将在后续阶段实现。

## 运行方式

1. 使用 DevEco Studio 打开项目根目录。
2. 等待工程同步完成。
3. 选择 `entry` 模块和 HarmonyOS 模拟器或真机。
4. 点击运行。

命令行构建时需要先确保 `DEVECO_SDK_HOME` 指向 DevEco Studio 的 SDK 目录，然后执行：

```powershell
hvigorw.bat assembleHap --mode module -p product=default -p module=entry@default
```

## 代码结构

- `pages`：三个 MVP 页面
- `components`：难度卡片、棋盘、格子、HUD、结果面板
- `models`：格子、难度和游戏状态
- `engine`：布雷、展开、胜负判断和游戏流程
- `theme`：默认冰蓝主题常量
- `storage`：后续本地存储接口预留

游戏算法是纯 ArkTS 代码，不依赖 ArkUI，便于阅读和单元测试。关键状态转换与 BFS 展开逻辑均带有中文注释。
