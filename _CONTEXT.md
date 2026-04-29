# 项目上下文快速索引

## 最近完成的任务
- 完成UI设计参考图片的实现(窄侧边栏、顶部选择器、卡片网格、图表区域)
- 实现紧凑型数据卡片组件(CompactMetricCard,支持图标、数值、变化百分比)
- 实现数据看板页面DashboardScreen(3行×4列指标卡片+折线图+环形图)
- 修改MainScreen布局(200px窄侧边栏+顶部双下拉选择器)
- 优化配色方案(绿色增长、橙色警告、红色下降)
- 完成店效通Windows程序开发
- 实现主题切换功能(浅色/深色模式+5种主题颜色)

## 当前进行中的任务
- 无(基础框架已完成,后续可扩展Riverpod状态管理和Isar数据库)

## 项目当前状态
- 店效通Windows程序已成功运行
- 基础UI框架完整实现
- 主题切换和自定义标题栏功能正常

## 重要文件位置
- 项目配置: `pubspec.yaml`
- 主入口文件: `lib/main.dart`
- 规则配置: `.qoder/rules/qoder.md`
- 技术文档: `docs/tech/`

## 待办事项列表
- [ ] 集成Riverpod状态管理
- [ ] 集成Isar本地数据库
- [ ] 集成fl_chart数据可视化
- [ ] 实现店铺管理CRUD功能
- [ ] 实现订单数据录入和管理
- [ ] 完善供应商CRM功能
- [ ] 添加Excel导出功能
- [ ] 完善图片采集功能

## 关键决策记录
- 使用Flutter框架开发跨平台桌面应用
- 采用稳定版Flutter 3.41.6和Dart 3.11.4
- 保留模板的主题切换和自定义标题栏功能
- 使用Material 3设计规范
- 侧边栏+主内容区布局架构
- 使用CompactMetricCard替代MetricCard实现紧凑型指标展示
- 使用Row+Column布局替代GridView.count避免布局冲突
- 数据卡片固定高度120px，使用MainAxisAlignment.spaceBetween分布内容

## 技术栈版本信息
- **Flutter**: 3.41.6 (stable channel)
- **Dart**: 3.11.4
- **DevTools**: 2.54.2
- **主要依赖**: 
  - cupertino_icons: ^1.0.8
  - window_manager: ^0.5.1
  - shared_preferences: ^2.2.2
  - flutter_lints: ^6.0.0 (dev)

## 技术文档位置
- Flutter技术文档: `docs/tech/flutter-3.41.6.md`
- Dart技术文档: `docs/tech/dart-3.11.4.md`