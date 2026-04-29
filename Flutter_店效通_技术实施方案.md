# 🚀 Flutter 店效通(ShopEff) 技术实施方案

> 📅 **文档日期**：2026年4月18日  
> 🎯 **产品定位**：拼多多多店铺数据管理工具  
> 💻 **技术栈**：Flutter 3.x + Riverpod + Isar + fl_chart  
> 👥 **目标用户**：拼多多无货源多店铺卖家  
> 📝 **文档版本**：v1.0

---

## 📋 目录

1. [技术架构设计](#1-技术架构设计)
2. [项目结构与依赖配置](#2-项目结构与依赖配置)
3. [数据库设计](#3-数据库设计)
4. [状态管理架构](#4-状态管理架构)
5. [核心功能模块实现](#5-核心功能模块实现)
6. [UI组件实现方案](#6-ui组件实现方案)
7. [主题切换功能](#7-主题切换功能)
8. [性能优化策略](#8-性能优化策略)
9. [开发实施步骤](#9-开发实施步骤)

---

## 1. 技术架构设计

### 1.1 整体架构（Clean Architecture）

```
┌─────────────────────────────────────────────────────┐
│              表现层 (Presentation)                   │
│  ┌──────────┬──────────┬──────────┬──────────┐     │
│  │ 店铺管理  │ 数据看板  │ 汇总分析  │ 供应商   │     │
│  │  Screens │ Screens  │ Screens  │ Screens  │     │
│  └──────────┴──────────┴──────────┴──────────┘     │
│                        ↓ ↑                          │
│  ┌──────────────────────────────────────────┐      │
│  │           Widgets (可复用组件)            │      │
│  │  StoreCard / MetricCard / ChartWidget    │      │
│  └──────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────┘
                        ↓ ↑
┌─────────────────────────────────────────────────────┐
│              业务逻辑层 (Domain)                      │
│  ┌──────────┬──────────┬──────────┬──────────┐     │
│  │ 店铺服务  │ 数据服务  │ 聚合服务  │ 供应商   │     │
│  │ Service  │ Service  │ Service  │ Service  │     │
│  └──────────┴──────────┴──────────┴──────────┘     │
│                        ↓ ↑                          │
│  ┌──────────────────────────────────────────┐      │
│  │         Use Cases (业务用例)              │      │
│  │  GetStoreData / AggregateSummary         │      │
│  └──────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────┘
                        ↓ ↑
┌─────────────────────────────────────────────────────┐
│              数据层 (Data)                            │
│  ┌──────────┬──────────┬──────────┬──────────┐     │
│  │ API客户端│ 本地数据库│ 文件存储  │ 缓存管理  │     │
│  │ (Dio)   │ (Isar)   │ (Excel)  │ (Memory) │     │
│  └──────────┴──────────┴──────────┴──────────┘     │
│                        ↓ ↑                          │
│  ┌──────────────────────────────────────────┐      │
│  │      Repositories (数据仓库抽象)          │      │
│  │  StoreRepository / SummaryRepository     │      │
│  └──────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────┘
```

### 1.2 技术栈选型

| 层级 | 技术 | 版本 | 用途 |
|------|------|------|------|
| **框架** | Flutter | 3.x | 跨平台桌面应用 |
| **状态管理** | Riverpod | 2.4.9+ | 全局状态管理 |
| **数据库** | Isar | 3.1.0+ | 本地高性能数据库 |
| **图表** | fl_chart | 0.65.0+ | 数据可视化 |
| **网络请求** | Dio | 5.4.0+ | HTTP客户端 |
| **图片处理** | image | 4.1.3+ | 图片采集处理 |
| **Excel导出** | excel | 4.0.3+ | 报表导出 |
| **窗口管理** | window_manager | 0.3.7+ | 自定义窗口 |

### 1.3 数据流向图

```
用户操作
   ↓
UI组件（Widget）
   ↓
Provider（Riverpod状态）
   ↓
Use Case（业务逻辑）
   ↓
Service（数据服务）
   ↓
Repository（数据仓库）
   ↓
┌──────────────┬──────────────┐
│  API数据源   │  本地数据库   │
│  (拼多多)    │  (Isar)      │
└──────────────┴──────────────┘
   ↓                    ↓
原始数据            持久化数据
   ↓                    ↓
   └────────┬──────────┘
            ↓
      数据转换/聚合
            ↓
      更新Provider
            ↓
      UI自动刷新
```

---

## 2. 项目结构与依赖配置

### 2.1 项目目录结构

```
shop_eff/
├── lib/
│   ├── core/                      # 核心层
│   │   ├── constants/             # 常量定义
│   │   │   ├── app_constants.dart
│   │   │   └── api_constants.dart
│   │   ├── theme/                 # 主题配置
│   │   │   ├── app_themes.dart    # 浅色/深色主题
│   │   │   ├── app_colors.dart    # 颜色定义
│   │   │   └── app_spacing.dart   # 间距规范
│   │   ├── utils/                 # 工具类
│   │   │   ├── date_utils.dart
│   │   │   ├── format_utils.dart
│   │   │   └── storage_utils.dart
│   │   ├── widgets/               # 全局组件
│   │   │   ├── metric_card.dart   # 数据卡片
│   │   │   ├── store_card.dart    # 店铺卡片
│   │   │   ├── chart_widget.dart  # 图表容器
│   │   │   └── theme_switcher.dart # 主题切换按钮
│   │   └── providers/             # 全局Provider
│   │       ├── app_providers.dart
│   │       └── theme_provider.dart
│   │
│   ├── data/                      # 数据层
│   │   ├── datasources/           # 数据源
│   │   │   ├── api_datasource.dart
│   │   │   └── local_datasource.dart
│   │   ├── models/                # 数据模型
│   │   │   ├── store_model.dart
│   │   │   ├── order_model.dart
│   │   │   ├── supplier_model.dart
│   │   │   └── summary_model.dart
│   │   └── repositories/          # 仓库实现
│   │       ├── store_repository_impl.dart
│   │       ├── order_repository_impl.dart
│   │       └── summary_repository_impl.dart
│   │
│   ├── domain/                    # 业务逻辑层
│   │   ├── entities/              # 实体
│   │   │   ├── store_entity.dart
│   │   │   └── order_entity.dart
│   │   ├── repositories/          # 仓库接口
│   │   │   ├── store_repository.dart
│   │   │   └── order_repository.dart
│   │   └── usecases/              # 用例
│   │       ├── get_store_data.dart
│   │       └── aggregate_summary.dart
│   │
│   ├── features/                  # 功能模块
│   │   ├── store/                 # 店铺管理
│   │   │   ├── presentation/
│   │   │   │   ├── screens/
│   │   │   │   │   ├── store_list_screen.dart
│   │   │   │   │   └── store_detail_screen.dart
│   │   │   │   └── providers/
│   │   │   │       └── store_providers.dart
│   │   │   └── widgets/
│   │   │       └── store_switcher.dart
│   │   │
│   │   ├── dashboard/             # 数据看板
│   │   │   ├── presentation/
│   │   │   │   ├── screens/
│   │   │   │   │   └── dashboard_screen.dart
│   │   │   │   └── providers/
│   │   │   │       └── dashboard_providers.dart
│   │   │   └── widgets/
│   │   │       ├── sales_chart.dart
│   │   │       └── order_list.dart
│   │   │
│   │   ├── summary/               # 汇总分析
│   │   │   ├── presentation/
│   │   │   │   ├── screens/
│   │   │   │   │   └── summary_screen.dart
│   │   │   │   └── providers/
│   │   │   │       └── summary_providers.dart
│   │   │   └── widgets/
│   │   │       ├── finance_cards.dart
│   │   │       ├── order_cards.dart
│   │   │       └── return_cards.dart
│   │   │
│   │   ├── supplier/              # 供应商管理
│   │   │   ├── presentation/
│   │   │   │   ├── screens/
│   │   │   │   │   └── supplier_screen.dart
│   │   │   │   └── providers/
│   │   │   │       └── supplier_providers.dart
│   │   │   └── widgets/
│   │   │       └── supplier_card.dart
│   │   │
│   │   └── collector/             # 商品采集（后期）
│   │       └── ...
│   │
│   └── main.dart                  # 应用入口
│
├── assets/                        # 资源文件
│   ├── images/                    # 图片
│   ├── icons/                     # 图标
│   └── fonts/                     # 字体
│
├── test/                          # 测试文件
│   ├── unit/                      # 单元测试
│   ├── widget/                    # Widget测试
│   └── integration/               # 集成测试
│
├── windows/                       # Windows平台配置
│
├── pubspec.yaml                   # 依赖配置
└── README.md                      # 项目说明
```

### 2.2 完整依赖配置

```yaml
# pubspec.yaml

name: shop_eff
description: 店效通 - 拼多多多店铺数据管理工具
version: 1.0.0+1
publish_to: 'none'

environment:
  sdk: '>=3.2.0 <4.0.0'
  flutter: '>=3.16.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter

  # 状态管理
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.0
  
  # 本地数据库
  isar: ^3.1.0
  isar_flutter_libs: ^3.1.0
  
  # 数据可视化
  fl_chart: ^0.65.0
  
  # 网络请求
  dio: ^5.4.0
  retrofit: ^4.0.0
  
  # 图片处理
  image: ^4.1.3
  cached_network_image: ^3.3.0
  
  # 窗口管理
  window_manager: ^0.3.7
  tray_manager: ^0.2.2
  
  # 工具类
  excel: ^4.0.3
  path_provider: ^2.1.2
  intl: ^0.19.0
  logger: ^2.0.2
  shared_preferences: ^2.2.2
  flutter_spinkit: ^5.2.0
  flutter_local_notifications: ^16.3.0
  
  # UI组件
  flutter_markdown: ^0.6.18

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  
  # 代码生成
  build_runner: ^2.4.8
  riverpod_generator: ^2.3.0
  isar_generator: ^3.1.0
  retrofit_generator: ^8.0.0
  freezed: ^2.4.5
  json_serializable: ^6.7.1

flutter:
  uses-material-design: true
  
  assets:
    - assets/images/
    - assets/icons/
  
  fonts:
    - family: PingFang
      fonts:
        - asset: assets/fonts/PingFang-Regular.ttf
        - asset: assets/fonts/PingFang-Medium.ttf
          weight: 500
        - asset: assets/fonts/PingFang-Bold.ttf
          weight: 700
```

### 2.3 初始化命令

```bash
# 1. 创建Flutter项目
flutter create --org com.shopeff --platforms windows shop_eff

# 2. 进入项目目录
cd shop_eff

# 3. 安装依赖
flutter pub get

# 4. 运行代码生成
flutter pub run build_runner build --delete-conflicting-outputs

# 5. 运行项目
flutter run -d windows
```

---

## 3. 数据库设计

### 3.1 店铺表（stores）

```dart
// lib/data/models/store_model.dart

import 'package:isar/isar.dart';

part 'store_model.g.dart';

@collection
class StoreModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String storeId;           // 拼多多店铺ID
  
  late String storeName;         // 店铺名称
  late String category;          // 主营类目
  late String status;            // 运营状态：active/inactive
  
  // 授权信息
  String? accessToken;           // API访问令牌
  DateTime? tokenExpiry;         // 令牌过期时间
  
  // 设置
  int sortOrder = 0;             // 排序顺序
  bool isFavorite = false;       // 是否收藏
  String? group;                 // 分组名称
  
  // 统计数据
  double todaySales = 0.0;       // 今日销售额
  int todayOrders = 0;           // 今日订单数
  
  late DateTime createdAt;
  late DateTime updatedAt;
}
```

### 3.2 订单表（orders）

```dart
// lib/data/models/order_model.dart

import 'package:isar/isar.dart';

part 'order_model.g.dart';

@collection
class OrderModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String orderId;           // 订单号
  
  @Index
  late String storeId;           // 所属店铺
  
  // 订单信息
  late String productName;       // 商品名称
  late double amount;            // 订单金额
  late double cost;              // 成本
  late double profit;            // 利润
  
  // 状态
  late String status;            // pending/shipped/completed/refunded
  String? refundStatus;          // 退款状态
  
  // 供应商
  String? supplierId;            // 供应商ID
  
  // 时间
  late DateTime createdAt;       // 下单时间
  DateTime? shippedAt;           // 发货时间
  DateTime? completedAt;         // 完成时间
  
  // 退货信息
  bool isReturned = false;       // 是否退货
  double? refundAmount;          // 退款金额
  String? returnReason;          // 退货原因
}
```

### 3.3 供应商表（suppliers）

```dart
// lib/data/models/supplier_model.dart

import 'package:isar/isar.dart';

part 'supplier_model.g.dart';

@collection
class SupplierModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  late String supplierId;        // 供应商ID
  
  late String name;              // 供应商名称
  String? category;              // 主营类目
  String? contact;               // 联系方式
  
  // 评分
  double overallScore = 5.0;     // 综合评分
  double deliveryScore = 5.0;    // 发货速度
  double qualityScore = 5.0;     // 质量评分
  double serviceScore = 5.0;     // 服务评分
  
  // 统计数据
  int totalOrders = 0;           // 总订单数
  int returnCount = 0;           // 退货次数
  double returnRate = 0.0;       // 退货率
  
  // 关联店铺
  List<String> storeIds = [];    // 服务的店铺列表
  
  late DateTime createdAt;
  late DateTime updatedAt;
}
```

### 3.4 汇总数据表（summaries）

```dart
// lib/data/models/summary_model.dart

import 'package:isar/isar.dart';

part 'summary_model.g.dart';

@collection
class SummaryModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true, composite: [CompositeIndex('period')])
  late String dateKey;           // 日期键：2026-04-18
  
  late String period;            // day/week/month
  
  // 时间范围
  late DateTime startDate;
  late DateTime endDate;
  
  // 财务数据
  double totalSales = 0.0;       // 总销售额
  double totalProfit = 0.0;      // 总利润
  double avgProfitRate = 0.0;    // 平均利润率
  double totalCost = 0.0;        // 总成本
  
  // 订单数据
  int totalOrders = 0;           // 总订单量
  int completedOrders = 0;       // 已完成
  int pendingOrders = 0;         // 待发货
  int abnormalOrders = 0;        // 异常订单
  
  // 退货数据
  int returnOrders = 0;          // 退货订单数
  double returnAmount = 0.0;     // 退货金额
  double avgReturnRate = 0.0;    // 平均退货率
  int pendingRefunds = 0;        // 待处理退款
  
  // 对比数据
  double salesChange = 0.0;      // 销售额变化%
  double profitChange = 0.0;     // 利润变化%
  double ordersChange = 0.0;     // 订单变化%
  
  late DateTime createdAt;
  late DateTime updatedAt;
}
```

### 3.5 Isar数据库初始化

```dart
// lib/core/utils/database.dart

import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/models/store_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/supplier_model.dart';
import '../../data/models/summary_model.dart';

class DatabaseService {
  static late Isar isar;
  
  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [
        StoreModelSchema,
        OrderModelSchema,
        SupplierModelSchema,
        SummaryModelSchema,
      ],
      directory: dir.path,
    );
  }
}
```

---

## 4. 状态管理架构

### 4.1 全局Provider结构

```dart
// lib/core/providers/app_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 当前选中的店铺ID（null表示"全部店铺"）
final currentStoreProvider = StateProvider<String?>((ref) => null);

/// 时间范围选择
final summaryPeriodProvider = StateProvider<String>((ref) => 'day');

/// 数据刷新状态
final isRefreshingProvider = StateProvider<bool>((ref) => false);
```

### 4.2 主题状态管理

```dart
// lib/core/providers/theme_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ThemeModeType {
  light,
  dark,
  system,
}

class ThemeNotifier extends StateNotifier<ThemeModeType> {
  ThemeNotifier() : super(ThemeModeType.system) {
    _loadTheme();
  }

  static const String _themeKey = 'app_theme_mode';

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeString = prefs.getString(_themeKey);
      if (themeString != null) {
        state = ThemeModeType.values.firstWhere(
          (e) => e.toString() == themeString,
          orElse: () => ThemeModeType.system,
        );
      }
    } catch (e) {
      print('加载主题失败: $e');
    }
  }

  Future<void> _saveTheme(ThemeModeType mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, mode.toString());
    } catch (e) {
      print('保存主题失败: $e');
    }
  }

  void toggleTheme() {
    final newMode = state == ThemeModeType.light 
        ? ThemeModeType.dark 
        : ThemeModeType.light;
    state = newMode;
    _saveTheme(newMode);
  }

  void setTheme(ThemeModeType mode) {
    state = mode;
    _saveTheme(mode);
  }

  ThemeMode get themeMode {
    switch (state) {
      case ThemeModeType.light:
        return ThemeMode.light;
      case ThemeModeType.dark:
        return ThemeMode.dark;
      case ThemeModeType.system:
        return ThemeMode.system;
    }
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeModeType>((ref) {
  return ThemeNotifier();
});
```

### 4.3 汇总分析Provider

```dart
// lib/features/summary/presentation/providers/summary_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/summary_model.dart';
import '../../../../domain/services/summary_aggregator.dart';

/// 汇总数据Provider
final summaryDataProvider = FutureProvider<SummaryModel>((ref) async {
  final period = ref.watch(summaryPeriodProvider);
  final aggregator = ref.watch(summaryAggregatorProvider);
  
  final now = DateTime.now();
  DateTime startDate;
  DateTime endDate = now;
  
  switch (period) {
    case 'day':
      startDate = DateTime(now.year, now.month, now.day);
      break;
    case 'week':
      startDate = now.subtract(Duration(days: now.weekday - 1));
      break;
    case 'month':
      startDate = DateTime(now.year, now.month, 1);
      break;
    default:
      startDate = now;
  }
  
  // 先尝试从缓存读取
  final cached = await _getCachedSummary(startDate, period);
  if (cached != null) return cached;
  
  // 缓存未命中，重新计算
  final summary = await aggregator.aggregateAllStores(
    startDate: startDate,
    endDate: endDate,
    period: period,
  );
  
  // 保存到缓存
  await _cacheSummary(summary);
  
  return summary;
});

/// 销售趋势Provider
final salesTrendProvider = FutureProvider<List<SalesTrendPoint>>((ref) async {
  final aggregator = ref.watch(summaryAggregatorProvider);
  final now = DateTime.now();
  
  final points = <SalesTrendPoint>[];
  for (int i = 6; i >= 0; i--) {
    final date = now.subtract(Duration(days: i));
    final summary = await aggregator.getDailySummary(date);
    points.add(SalesTrendPoint(
      date: date,
      sales: summary.totalSales,
      profit: summary.totalProfit,
    ));
  }
  
  return points;
});

/// 店铺销售占比Provider
final storeSalesPercentProvider = FutureProvider<List<StorePercent>>((ref) async {
  // 实现店铺销售占比计算
  return [];
});
```

### 4.4 数据聚合服务

```dart
// lib/domain/services/summary_aggregator.dart

import 'package:isar/isar.dart';
import '../../data/models/summary_model.dart';
import '../../data/models/order_model.dart';
import '../../core/utils/database.dart';

class SummaryAggregator {
  /// 聚合所有店铺数据
  Future<SummaryModel> aggregateAllStores({
    required DateTime startDate,
    required DateTime endDate,
    required String period,
  }) async {
    final isar = DatabaseService.isar;
    
    // 使用数据库聚合函数（性能更优）
    final orders = await isar.orders
        .filter()
        .createdAtBetween(startDate, endDate)
        .findAll();
    
    // 计算财务指标
    double totalSales = 0;
    double totalProfit = 0;
    double totalCost = 0;
    
    for (final order in orders) {
      if (order.status != 'refunded') {
        totalSales += order.amount;
        totalProfit += order.profit;
        totalCost += order.cost;
      }
    }
    
    final avgProfitRate = totalSales > 0 
        ? (totalProfit / totalSales * 100) 
        : 0.0;
    
    // 计算订单指标
    final totalOrders = orders.length;
    final completedOrders = orders.where((o) => o.status == 'completed').length;
    final pendingOrders = orders.where((o) => o.status == 'pending').length;
    final abnormalOrders = orders.where((o) => 
        o.status == 'refunded' || o.refundStatus != null).length;
    
    // 计算退货指标
    final returnOrders = orders.where((o) => o.isReturned).length;
    final returnAmount = orders.where((o) => o.isReturned)
        .fold<double>(0, (sum, o) => sum + (o.refundAmount ?? 0));
    final avgReturnRate = totalOrders > 0 
        ? (returnOrders / totalOrders * 100) 
        : 0.0;
    final pendingRefunds = orders.where((o) => 
        o.refundStatus == 'pending').length;
    
    // 构建汇总数据
    return SummaryModel()
      ..dateKey = startDate.toString().substring(0, 10)
      ..period = period
      ..startDate = startDate
      ..endDate = endDate
      ..totalSales = totalSales
      ..totalProfit = totalProfit
      ..avgProfitRate = avgProfitRate
      ..totalCost = totalCost
      ..totalOrders = totalOrders
      ..completedOrders = completedOrders
      ..pendingOrders = pendingOrders
      ..abnormalOrders = abnormalOrders
      ..returnOrders = returnOrders
      ..returnAmount = returnAmount
      ..avgReturnRate = avgReturnRate
      ..pendingRefunds = pendingRefunds
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
  }
}

final summaryAggregatorProvider = Provider<SummaryAggregator>((ref) {
  return SummaryAggregator();
});
```

---

## 5. 核心功能模块实现

### 5.1 多店铺切换机制

```dart
// lib/features/store/widgets/store_switcher.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/store_model.dart';

class StoreSwitcher extends ConsumerWidget {
  const StoreSwitcher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(storeListProvider);
    final currentStore = ref.watch(currentStoreProvider);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: DropdownButton<String?>(
        value: currentStore,
        isExpanded: true,
        underline: const SizedBox(),
        items: [
          // 全部店铺
          DropdownMenuItem(
            value: null,
            child: Row(
              children: [
                const Icon(Icons.store, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  '全部店铺 (${stores.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          // 各店铺
          ...stores.map((store) {
            return DropdownMenuItem(
              value: store.storeId,
              child: Row(
                children: [
                  Icon(
                    _getStoreIcon(store.status),
                    color: _getStoreColor(store.status),
                  ),
                  const SizedBox(width: 8),
                  Text(store.storeName),
                  const Spacer(),
                  Text(
                    '¥${(store.todaySales / 1000).toStringAsFixed(0)}k',
                    style: TextStyle(
                      color: _getStoreColor(store.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
        onChanged: (value) {
          ref.read(currentStoreProvider.notifier).state = value;
        },
      ),
    );
  }
  
  IconData _getStoreIcon(String status) {
    return status == 'active' ? Icons.check_circle : Icons.cancel;
  }
  
  Color _getStoreColor(String status) {
    return status == 'active' ? AppColors.success : AppColors.error;
  }
}
```

### 5.2 数据看板实现

```dart
// lib/features/dashboard/presentation/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_providers.dart';
import '../../../../core/widgets/metric_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeData = ref.watch(currentStoreDataProvider);
    
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 页面标题
            const Text(
              '📊 数据看板',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // 核心指标卡片
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 2.0,
              children: [
                MetricCard(
                  icon: Icons.attach_money,
                  title: '销售额',
                  value: '¥${storeData.todaySales.toStringAsFixed(0)}',
                  color: Colors.green,
                  changePercent: storeData.salesChange,
                ),
                MetricCard(
                  icon: Icons.shopping_bag,
                  title: '订单数',
                  value: storeData.todayOrders.toString(),
                  color: Colors.blue,
                  changePercent: storeData.ordersChange,
                ),
                MetricCard(
                  icon: Icons.trending_up,
                  title: '利润',
                  value: '¥${storeData.profit.toStringAsFixed(0)}',
                  color: Colors.purple,
                  changePercent: storeData.profitChange,
                ),
                MetricCard(
                  icon: Icons.percent,
                  title: '利润率',
                  value: '${storeData.profitRate.toStringAsFixed(1)}%',
                  color: Colors.orange,
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // 销售趋势图
            const SizedBox(
              height: 300,
              child: SalesTrendChart(),
            ),
            
            const SizedBox(height: 30),
            
            // 最近订单列表
            const Text(
              '最近订单',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const RecentOrderList(),
          ],
        ),
      ),
    );
  }
}
```

---

## 6. UI组件实现方案

### 6.1 数据卡片组件

```dart
// lib/core/widgets/metric_card.dart

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final double? changePercent;
  final VoidCallback? onTap;

  const MetricCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    this.changePercent,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const Spacer(),
                if (changePercent != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: changePercent! > 0 
                          ? AppColors.success.withOpacity(0.1)
                          : AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${changePercent! > 0 ? '↑' : '↓'} ${changePercent!.abs().toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: changePercent! > 0 
                            ? AppColors.success 
                            : AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 6.2 主题配色定义

```dart
// lib/core/theme/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  // 主色调
  static const primary = Color(0xFF2563EB);
  static const primaryLight = Color(0xFF60A5FA);
  static const primaryDark = Color(0xFF1D4ED8);
  
  // 状态色
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const info = Color(0xFF3B82F6);
  
  // 背景色
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);
  
  // 文字色
  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF64748B);
  static const textLight = Color(0xFF94A3B8);
  
  // 边框
  static const border = Color(0xFFE2E8F0);
  
  // 店铺主题色
  static const storeColors = [
    Color(0xFF10B981),
    Color(0xFF2563EB),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];
}
```

---

## 7. 主题切换功能

### 7.1 主题配置

```dart
// lib/core/theme/app_themes.dart

import 'package:flutter/material.dart';

class AppThemes {
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF2563EB),
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    cardColor: Colors.white,
    dividerColor: const Color(0xFFE2E8F0),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF2563EB),
      secondary: Color(0xFF10B981),
      surface: Colors.white,
      error: Color(0xFFEF4444),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFF0F172A),
      onError: Colors.white,
    ),
  );

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF3B82F6),
    scaffoldBackgroundColor: const Color(0xFF0F172A),
    cardColor: const Color(0xFF1E293B),
    dividerColor: const Color(0xFF334155),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF3B82F6),
      secondary: Color(0xFF10B981),
      surface: Color(0xFF1E293B),
      error: Color(0xFFEF4444),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Color(0xFFF8FAFC),
      onError: Colors.white,
    ),
  );
}
```

### 7.2 主题切换按钮

```dart
// lib/core/widgets/theme_switcher.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';

class ThemeSwitcher extends ConsumerWidget {
  const ThemeSwitcher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeModeType.dark;
    
    return Tooltip(
      message: isDark ? '切换到浅色模式' : '切换到深色模式',
      child: IconButton(
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return RotationTransition(
              turns: animation,
              child: child,
            );
          },
          child: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            key: ValueKey(isDark),
            color: isDark ? Colors.amber : Colors.grey[700],
            size: 22,
          ),
        ),
        onPressed: () {
          ref.read(themeProvider.notifier).toggleTheme();
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isDark ? '已切换到浅色模式 ☀️' : '已切换到深色模式 🌙'),
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        },
      ),
    );
  }
}
```

### 7.3 主应用集成

```dart
// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_themes.dart';
import 'core/providers/theme_provider.dart';
import 'core/utils/database.dart';
import 'features/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化数据库
  await DatabaseService.init();
  
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeNotifier = ref.read(themeProvider.notifier);
    
    return MaterialApp(
      title: '店效通 ShopEff',
      debugShowCheckedModeBanner: false,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeNotifier.themeMode,
      home: const HomeScreen(),
    );
  }
}
```

---

## 8. 性能优化策略

### 8.1 优化策略矩阵

| 优化项 | 方法 | 效果 | 实施难度 |
|--------|------|------|---------|
| **数据缓存** | Isar本地缓存5分钟 | API调用减少80% | ⭐⭐ |
| **增量更新** | 只更新变化数据 | 刷新速度提升5倍 | ⭐⭐⭐ |
| **数据库索引** | 关键字段建索引 | 查询速度提升10倍 | ⭐ |
| **图表采样** | 大数据量时采样 | 渲染流畅度提升3倍 | ⭐⭐ |
| **懒加载** | 按需加载组件 | 启动速度提升3倍 | ⭐⭐ |
| **Isolate计算** | 后台线程计算 | UI不卡顿 | ⭐⭐⭐ |

### 8.2 缓存策略实现

```dart
// lib/core/services/cache_strategy.dart

class CacheStrategy {
  static final Map<String, CacheEntry> _memoryCache = {};
  
  Future<T> getWithCache<T>({
    required String key,
    required Future<T> Function() fetcher,
    Duration validity = const Duration(minutes: 5),
  }) async {
    // L1: 内存缓存
    final memoryCache = _memoryCache[key];
    if (memoryCache != null && !memoryCache.isExpired) {
      return memoryCache.data as T;
    }
    
    // L2: 数据库缓存
    final dbCache = await _getFromDatabase(key);
    if (dbCache != null && !dbCache.isExpired(validity)) {
      _memoryCache[key] = dbCache;
      return dbCache.data as T;
    }
    
    // L3: 网络请求
    final data = await fetcher();
    
    // 写入缓存
    _memoryCache[key] = CacheEntry(data, DateTime.now());
    await _saveToDatabase(key, data);
    
    return data;
  }
}

class CacheEntry {
  final dynamic data;
  final DateTime cachedAt;
  
  CacheEntry(this.data, this.cachedAt);
  
  bool get isExpired {
    return DateTime.now().difference(cachedAt) > const Duration(minutes: 5);
  }
  
  bool isExpired(Duration validity) {
    return DateTime.now().difference(cachedAt) > validity;
  }
}
```

---

## 9. 开发实施步骤

### Phase 1: 基础框架（第1-2周）

| 任务 | 时间 | 优先级 |
|------|------|--------|
| 搭建Flutter项目 | 2天 | P0 |
| 配置依赖库 | 1天 | P0 |
| 设计数据库结构 | 2天 | P0 |
| 实现店铺管理CRUD | 3天 | P0 |
| 实现店铺选择器 | 2天 | P0 |
| 接入拼多多API | 3天 | P0 |
| 实现主题切换 | 2天 | P0 |

**交付物**：✅ 可添加/切换店铺，显示基础数据，支持主题切换

---

### Phase 2: 数据看板（第3-4周）

| 任务 | 时间 | 优先级 |
|------|------|--------|
| 单店铺数据看板 | 4天 | P0 |
| 数据卡片组件 | 2天 | P0 |
| 销售趋势图 | 3天 | P0 |
| 订单列表 | 2天 | P0 |
| UI优化 | 2天 | P1 |

**交付物**：✅ 单店铺完整数据看板

---

### Phase 3: 汇总分析（第5-6周）

| 任务 | 时间 | 优先级 |
|------|------|--------|
| 数据聚合服务 | 3天 | P0 |
| 汇总面板UI | 3天 | P0 |
| 财务/订单/退货卡片 | 3天 | P0 |
| 店铺占比饼图 | 2天 | P0 |
| 时间范围切换 | 2天 | P1 |
| 手动刷新 | 1天 | P1 |

**交付物**：✅ 多店铺汇总分析面板

---

### Phase 4: 供应商CRM（第7-8周）

| 任务 | 时间 | 优先级 |
|------|------|--------|
| 供应商CRUD | 3天 | P0 |
| 评分系统 | 3天 | P0 |
| 预警系统 | 2天 | P1 |
| 供应商对比 | 2天 | P1 |
| UI优化 | 2天 | P1 |

**交付物**：✅ 供应商管理系统

---

### Phase 5: 测试优化（第9-10周）

| 任务 | 时间 | 优先级 |
|------|------|--------|
| 单元测试 | 3天 | P1 |
| UI测试 | 2天 | P1 |
| 性能测试 | 2天 | P1 |
| 用户测试 | 3天 | P0 |
| Bug修复 | 3天 | P0 |
| 打包发布 | 2天 | P0 |

**交付物**：✅ 正式发布版本

---

## 📎 附录

### UI预览图清单

| 文件 | 说明 | 路径 |
|------|------|------|
| logo_design.svg | Logo设计 | [查看](../docs/logo_design.svg) |
| ui_preview_summary_dashboard.svg | 汇总分析面板（浅色） | [查看](../docs/ui_preview_summary_dashboard.svg) |
| ui_preview_dark_theme.svg | 汇总分析面板（深色） | [查看](../docs/ui_preview_dark_theme.svg) |
| ui_preview_compact_layout.svg | 汇总分析面板（紧凑） | [查看](../docs/ui_preview_compact_layout.svg) |
| ui_preview_theme_switch.svg | 主题切换演示 | [查看](../docs/ui_preview_theme_switch.svg) |
| ui_preview_store_management.svg | 店铺管理主页 | [查看](../docs/ui_preview_store_management.svg) |
| ui_preview_single_store_dashboard.svg | 单店铺数据看板 | [查看](../docs/ui_preview_single_store_dashboard.svg) |
| ui_preview_supplier.svg | 供应商管理界面 | [查看](../docs/ui_preview_supplier.svg) |

---

> 📅 **文档版本**：v1.0  
> 🔄 **更新周期**：每两周更新  
> 👤 **维护者**：店效通开发团队

---

**🚀 店效通（ShopEff）- 让店铺运营更高效！**
