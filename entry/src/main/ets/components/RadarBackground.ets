import { MineTheme } from '../theme/ThemeConfig';

@Component
export struct RadarBackground {
  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 145,
          colors: [
            [MineTheme.BACKGROUND_GLOW, 0],
            [MineTheme.BACKGROUND_MIDDLE, 0.42],
            [MineTheme.BACKGROUND, 1]
          ]
        })

      Row()
        .width('78%')
        .aspectRatio(1)
        .backgroundColor('#00202F42')
        .border({ width: 1, color: '#2861E5FF' })
        .borderRadius(999)
        .opacity(0.7)

      Row()
        .width('54%')
        .aspectRatio(1)
        .backgroundColor('#00152B3D')
        .border({ width: 1, color: '#225EE6B1' })
        .borderRadius(999)

      Row()
        .width('30%')
        .aspectRatio(1)
        .backgroundColor('#00152B3D')
        .border({ width: 1, color: '#245EE6B1' })
        .borderRadius(999)

      Column()
        .width('58%')
        .height('22%')
        .backgroundColor(MineTheme.BACKGROUND_PURPLE)
        .borderRadius(180)
        .blur(90)
        .opacity(0.28)
        .position({ x: '56%', y: '2%' })

      Column()
        .width('62%')
        .height('20%')
        .backgroundColor(MineTheme.PRIMARY_DARK)
        .borderRadius(180)
        .blur(90)
        .opacity(0.22)
        .position({ x: '-20%', y: '72%' })

      Column()
        .width('92%')
        .height(1)
        .backgroundColor(MineTheme.SCAN_LINE)
        .opacity(0.12)
        .rotate({ angle: -18 })
    }
    .width('100%')
    .height('100%')
    // 背景延伸到状态栏与手势导航区，前景内容仍由页面安全区负责避让。
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .hitTestBehavior(HitTestMode.None)
  }
}
