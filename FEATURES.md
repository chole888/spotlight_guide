# SpotlightGuide 功能描述

## 概述

SpotlightGuide 是一个高度可定制的 Flutter 聚光灯引导组件，用于实现新手引导、功能介绍等场景。通过在页面上覆盖半透明蒙层并在目标区域"挖洞"，配合工具提示气泡，引导用户逐步了解应用功能。

## 核心功能

### 1. 多步骤引导流程
- 支持定义任意数量的引导步骤
- 自动按顺序展示，支持前进/后退/跳过
- 每步独立配置标题、描述、形状、位置等
- 步骤指示器显示当前进度（1/3）

### 2. 四种高亮形状
- **圆形 (circle)** — 适合图标、头像等圆形元素
- **矩形 (rect)** — 适合列表项、卡片
- **圆角矩形 (roundedRect)** — 最常用，圆角可配置
- **椭圆 (oval)** — 适合宽高比差异大的元素

### 3. 智能工具提示定位
- **自动定位 (auto)** — 根据目标元素位置自动选择最佳方向
- 支持手动指定：上方、下方、左侧、右侧
- 提示气泡带有方向箭头指向目标区域
- 自动边界检测，防止提示超出屏幕

### 4. 丰富的动画效果
- 步骤切换平滑过渡动画
- 高亮区域脉冲呼吸动画
- 可配置动画时长和曲线
- 渐入/渐出效果

### 5. 完全自定义内容
- 默认提供标题+描述+按钮的标准布局
- 支持通过 `customContent` 完全自定义提示内容
- 自定义内容回调提供 `next` 和 `skip` 函数

### 6. 控制器管理
- `SpotlightController` 提供完整的生命周期管理
- 支持 `start()`、`next()`、`previous()`、`skip()`
- `isActive` 和 `currentStep` 状态查询
- 自动释放 Overlay 资源

### 7. 便捷静态方法
- `SpotlightController.show()` 一行代码启动引导
- 自动创建和销毁控制器
- 完成/跳过后自动释放资源

## 样式配置

| 属性 | 说明 |
|------|------|
| overlayColor | 蒙层颜色 |
| overlayOpacity | 蒙层透明度 (0-1) |
| tooltipBackgroundColor | 提示背景色 |
| tooltipTextColor | 提示文字颜色 |
| tooltipBorderRadius | 提示圆角 |
| tooltipMaxWidth | 提示最大宽度 |
| tooltipArrowSize | 箭头大小 |
| pulseAnimation | 是否启用脉冲动画 |
| showStepIndicator | 显示步骤指示器 |
| showSkipButton | 显示跳过按钮 |
| showNextButton | 显示下一步按钮 |

## 回调事件

- `onFinish` — 所有步骤完成
- `onSkip` — 用户跳过引导
- `onStepChanged` — 步骤切换
- `onStepShow` — 单步显示

## 安全机制

- `mounted` 检查防止异步回调访问已销毁组件
- `OverlayEntry` 在 dispose 时自动清理
- RenderBox null 安全检查
- 空步骤列表保护

## 测试覆盖

- 23 个单元/Widget 测试
- 覆盖数据模型、样式配置、控制器逻辑、提示组件交互
