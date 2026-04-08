# SpotlightGuide

高度可定制的 Flutter 聚光灯引导组件，支持多步骤新手引导、自定义高亮形状、动画过渡和智能工具提示定位。

## 功能特性

- 四种高亮形状：圆形、矩形、圆角矩形、椭圆
- 五种提示定位：自动、上、下、左、右
- 脉冲呼吸动画和平滑步骤过渡
- 完全自定义提示内容
- 控制器 API + 一行代码便捷调用
- 零外部依赖

## 安装

```yaml
dependencies:
  spotlight_guide: ^1.0.0
```

## 快速开始

### 1. 给目标组件添加 GlobalKey

```dart
final _buttonKey = GlobalKey();
final _avatarKey = GlobalKey();

// 在 Widget 中使用
IconButton(
  key: _buttonKey,
  icon: const Icon(Icons.search),
  onPressed: () {},
)
```

### 2. 一行代码启动引导

```dart
SpotlightController.show(
  context: context,
  steps: [
    GuideStep(
      targetKey: _buttonKey,
      title: '搜索功能',
      description: '点击这里搜索内容。',
      highlightShape: HighlightShape.circle,
    ),
    GuideStep(
      targetKey: _avatarKey,
      title: '个人中心',
      description: '查看你的个人信息。',
    ),
  ],
  onFinish: () => print('引导完成'),
);
```

## 详细用法

### 自定义样式

```dart
SpotlightController.show(
  context: context,
  steps: steps,
  style: const GuideStyle(
    overlayOpacity: 0.75,
    tooltipBackgroundColor: Color(0xFF2D2D2D),
    tooltipTextColor: Colors.white,
    tooltipBorderRadius: 16,
    pulseAnimation: true,
    nextButtonText: 'Got it',
    skipButtonText: 'Skip',
    finishButtonText: 'Done',
  ),
);
```

### 自定义提示内容

```dart
GuideStep(
  targetKey: _key,
  customContent: (next, skip) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star, color: Colors.amber, size: 40),
      const Text('自定义提示', style: TextStyle(color: Colors.white)),
      ElevatedButton(onPressed: next, child: const Text('下一步')),
    ],
  ),
)
```

### 使用控制器

```dart
late final SpotlightController _controller;

@override
void initState() {
  super.initState();
  _controller = SpotlightController(
    steps: [...],
    onFinish: () => print('完成'),
    onSkip: () => print('跳过'),
    onStepChanged: (index) => print('步骤 $index'),
  );
}

// 手动控制
_controller.start(context);
_controller.next();
_controller.previous();
_controller.skip();

@override
void dispose() {
  _controller.dispose();
  super.dispose();
}
```

### 高亮形状

| 形状 | 枚举值 | 适用场景 |
|------|--------|----------|
| 圆形 | `HighlightShape.circle` | 图标、头像、FAB |
| 矩形 | `HighlightShape.rect` | 列表项、输入框 |
| 圆角矩形 | `HighlightShape.roundedRect` | 卡片、按钮（默认） |
| 椭圆 | `HighlightShape.oval` | 宽高比差异大的元素 |

### 提示位置

| 位置 | 枚举值 | 说明 |
|------|--------|------|
| 自动 | `TooltipPosition.auto` | 自动选择空间最大的方向（默认） |
| 上方 | `TooltipPosition.top` | 强制在目标上方 |
| 下方 | `TooltipPosition.bottom` | 强制在目标下方 |
| 左侧 | `TooltipPosition.left` | 强制在目标左侧 |
| 右侧 | `TooltipPosition.right` | 强制在目标右侧 |

## API 参考

### GuideStep

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| targetKey | `GlobalKey` | 必填 | 目标组件的 key |
| title | `String?` | null | 标题文字 |
| description | `String?` | null | 描述文字 |
| customContent | `Widget Function(next, skip)?` | null | 自定义内容 |
| highlightShape | `HighlightShape` | roundedRect | 高亮形状 |
| highlightBorderRadius | `double` | 8.0 | 圆角半径 |
| highlightPadding | `EdgeInsets` | all(8) | 高亮额外内边距 |
| tooltipPosition | `TooltipPosition` | auto | 提示位置 |
| dismissible | `bool` | true | 点击蒙层进入下一步 |

### GuideStyle

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| overlayColor | `Color` | Colors.black | 蒙层颜色 |
| overlayOpacity | `double` | 0.6 | 蒙层透明度 |
| animationDuration | `Duration` | 350ms | 动画时长 |
| tooltipBackgroundColor | `Color` | Colors.white | 提示背景色 |
| tooltipTextColor | `Color` | Colors.black87 | 提示文字颜色 |
| tooltipBorderRadius | `double` | 12.0 | 提示圆角 |
| tooltipMaxWidth | `double` | 300.0 | 提示最大宽度 |
| showStepIndicator | `bool` | true | 显示步骤指示器 |
| showSkipButton | `bool` | true | 显示跳过按钮 |
| showNextButton | `bool` | true | 显示下一步按钮 |
| pulseAnimation | `bool` | true | 脉冲动画 |

## 项目结构

```
lib/
├── spotlight_guide.dart          # 导出入口
└── src/
    ├── guide_step.dart           # 步骤数据模型
    ├── guide_style.dart          # 样式配置
    ├── spotlight_painter.dart    # 聚光灯绘制器
    ├── tooltip_widget.dart       # 工具提示组件
    ├── spotlight_overlay.dart    # 蒙层核心组件
    └── spotlight_controller.dart # 流程控制器
```

## 测试

```bash
flutter test
```

23 个测试覆盖数据模型、样式、控制器、提示组件交互。

## 兼容性

- Flutter >= 3.10.0
- Dart >= 3.2.0
- 支持 Android / iOS / Web / macOS / Windows / Linux

## 许可证

MIT License
