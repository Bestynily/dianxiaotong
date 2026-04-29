# 🚀 店效通（ShopEff）完整分析与技术实施方案

> 📅 **文档日期**：2026年4月18日  
> 🎯 **产品定位**：拼多多多店铺数据管理工具  
> 💻 **技术栈**：Flutter Windows + Riverpod + Isar + fl_chart  
> 👥 **目标用户**：拼多多无货源多店铺卖家

---

## 📋 目录

1. [产品概述](#1-产品概述)
2. [用户画像与痛点分析](#2-用户画像与痛点分析)
3. [核心功能模块](#3-核心功能模块)
4. [系统架构设计](#4-系统架构设计)
5. [数据库设计](#5-数据库设计)
6. [状态管理架构](#6-状态管理架构)
7. [UI/UX设计规范](#7-uiux设计规范)
8. [核心技术实现](#8-核心技术实现)
9. [性能优化方案](#9-性能优化方案)
10. [开发路线图](#10-开发路线图)
11. [商业计划](#11-商业计划)
12. [风险评估](#12-风险评估)

---

## 1. 产品概述

### 🎯 产品定位

**店效通（ShopEff）** = 拼多多多店铺数据管理 + 供应商CRM + 智能选品采集 + 汇总分析

### 💡 核心价值

| 价值维度 | 说明 | 量化指标 |
|---------|------|---------|
| **效率提升** | 多店铺统一管理，减少重复操作 | 节省80%运营时间 |
| **数据驱动** | 实时数据看板，辅助决策 | 决策准确率提升50% |
| **风险预警** | 异常订单、退货率实时监控 | 损失降低60% |
| **利润增长** | 供应商评分、选品优化 | 利润率提升20% |

### 📊 竞品对比优势

| 维度 | 传统ERP | 店效通 | 优势 |
|------|---------|--------|------|
| **定位** | 大而全 | 专注无货源 | ✅ 更精准 |
| **价格** | ￥299-2000/月 | ￥68-199/月 | ✅ 便宜70% |
| **学习成本** | 高（100+功能） | 低（聚焦核心） | ✅ 上手快 |
| **用户体验** | 网页版卡顿 | 桌面端流畅 | ✅ 体验好 |
| **数据聚合** | 弱 | 强（汇总面板） | ✅ 全局视角 |

---

## 2. 用户画像与痛点分析

### 👥 核心用户画像

#### 典型用户：张老板

```
📊 基本信息
├── 年龄：28-35岁
├── 经验：2-5年电商经验
├── 店铺：3-8个拼多多店铺
├── 模式：无货源店群（1688代发）
├── 团队：1-3人（夫妻店/小团队）
├── 月销：10-50万
└── 利润：2-10万/月

💼 日常工作流程
├── 09:00 - 查看昨日各店铺数据（30分钟）
├── 10:00 - 处理异常订单和退款（1-2小时）
├── 14:00 - 选品上架新产品（2-3小时）
├── 16:00 - 跟进供应商发货（1小时）
├── 20:00 - 汇总当日数据（30分钟）
└── 22:00 - 规划次日工作（30分钟）

😫 核心痛点（按严重程度排序）
├── 1️⃣ 数据分散：登录多个后台，手动汇总（每天2小时）
├── 2️⃣ 异常处理慢：退款、投诉发现不及时（损失金钱）
├── 3️⃣ 供应商乱：Excel管理，发货慢、质量差无预警
├── 4️⃣ 选品困难：凭感觉上架，滞销率高
├── 5️⃣ 利润不清：不知道真实赚多少钱
└── 6️⃣ 重复操作：铺货、下单、填单号（每天3小时）

🎯 核心需求
├── 一屏看清所有店铺数据（1分钟内）
├── 异常情况及时预警（推送通知）
├── 供应商评分自动记录
├── 选品有数据支撑
├── 利润实时计算
└── 批量操作提效
```

### 📊 用户行为数据

| 操作 | 日均频次 | 平均耗时 | 痛点指数 | 优先级 |
|------|---------|---------|---------|--------|
| 查看店铺数据 | 5-10次 | 2-3分钟 | ⭐⭐⭐⭐⭐ | P0 |
| 切换店铺 | 20-30次 | 30秒 | ⭐⭐⭐⭐ | P0 |
| 处理异常订单 | 3-5次 | 10分钟 | ⭐⭐⭐⭐⭐ | P0 |
| 查看供应商 | 5-8次 | 2分钟 | ⭐⭐⭐⭐ | P1 |
| 数据汇总 | 1次 | 30-60分钟 | ⭐⭐⭐⭐⭐ | P0 |
| 选品上架 | 2-3次 | 1-2小时 | ⭐⭐⭐⭐ | P1 |

### 💡 用户体验设计原则

根据搜索的行业最佳实践，我们遵循以下原则：

1. **3秒原则**：任何操作响应<3秒
2. **一屏原则**：核心数据一屏展示，无需滚动
3. **三次点击原则**：任何功能3次点击内到达
4. **颜色语义化**：绿（正常）黄（预警）红（异常）
5. **数据可视化**：图表优于表格，趋势优于数字
6. **主动推送**：异常信息主动通知，无需用户查询
7. **渐进披露**：先看概要，再钻取细节

---

## 3. 核心功能模块

### 🎯 功能架构图

```
店效通（ShopEff）
├── 🏪 多店铺管理
│   ├── 店铺添加/授权
│   ├── 店铺切换（侧边栏/顶部选择器/快捷键）
│   ├── 店铺分组管理
│   └── 批量操作
│
├── 📊 数据看板（单店铺）
│   ├── 核心指标卡片（销售额/订单/利润）
│   ├── 销售趋势图
│   ├── 热销商品排行
│   └── 最近订单列表
│
├── 📈 汇总分析面板（多店铺）
│   ├── 财务汇总（总销售额/利润/成本）
│   ├── 订单汇总（总量/状态分布）
│   ├── 退货汇总（退货率/金额/原因）
│   ├── 销售趋势图（近7/30天）
│   ├── 店铺占比饼图
│   └── 数据导出（Excel）
│
├── 🏭 供应商CRM
│   ├── 供应商信息管理
│   ├── 评分系统（发货速度/质量/服务）
│   ├── 预警系统（断货/涨价/超时）
│   ├── 店铺-供应商关联
│   └── 供应商对比
│
├── 📦 订单管理
│   ├── 订单列表（多店铺）
│   ├── 订单状态跟踪
│   ├── 异常订单处理
│   └── 批量操作
│
├── 📸 商品采集（后期功能）
│   ├── 1688链接解析
│   ├── 图片自动下载
│   ├── 图片智能处理（尺寸/裁剪）
│   └── 自动命名与存储
│
├── 💰 利润分析
│   ├── 真实利润计算
│   ├── 成本明细
│   ├── 利润率趋势
│   └── 亏损预警
│
└── ⚠️ 预警中心
    ├── 异常订单预警
    ├── 高退货率预警
    ├── 供应商预警
    └── 系统通知
```

### 📋 功能优先级矩阵

| 模块 | 功能 | 优先级 | 开发周期 | 用户价值 | 技术难度 |
|------|------|--------|---------|---------|---------|
| **多店铺管理** | 店铺添加/切换 | P0 | 1周 | ⭐⭐⭐⭐⭐ | ⭐⭐ |
| **数据看板** | 单店铺数据展示 | P0 | 2周 | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| **汇总分析** | 多店铺汇总面板 | P0 | 2周 | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| **供应商CRM** | 供应商管理+评分 | P0 | 2周 | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| **订单管理** | 订单列表+跟踪 | P1 | 1周 | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| **预警中心** | 异常通知 | P1 | 1周 | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| **利润分析** | 利润计算 | P1 | 1周 | ⭐⭐⭐⭐ | ⭐⭐ |
| **商品采集** | 1688采集 | P2 | 3周 | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |

---

## 4. 系统架构设计

### 🏗️ 整体架构（Clean Architecture）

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

### 🔄 数据流向图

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

## 5. 数据库设计

### 📊 核心数据表

#### 5.1 店铺表（stores）

```dart
@collection
class StoreModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  String storeId;           // 拼多多店铺ID
  
  String storeName;         // 店铺名称
  String category;          // 主营类目
  String status;            // 运营状态
  
  // 授权信息
  String accessToken;       // API访问令牌
  DateTime tokenExpiry;     // 令牌过期时间
  
  // 设置
  int sortOrder;            // 排序顺序
  bool isFavorite;          // 是否收藏
  String? group;            // 分组名称
  
  DateTime createdAt;
  DateTime updatedAt;
}
```

#### 5.2 订单表（orders）

```dart
@collection
class OrderModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  String orderId;           // 订单号
  
  @Index
  String storeId;           // 所属店铺
  
  // 订单信息
  String productName;       // 商品名称
  double amount;            // 订单金额
  double cost;              // 成本
  double profit;            // 利润
  
  // 状态
  String status;            // pending/shipped/completed/refunded
  String? refundStatus;     // 退款状态
  
  // 供应商
  String? supplierId;       // 供应商ID
  
  // 时间
  DateTime createdAt;       // 下单时间
  DateTime? shippedAt;      // 发货时间
  DateTime? completedAt;    // 完成时间
  
  // 退货信息
  bool isReturned;          // 是否退货
  double? refundAmount;     // 退款金额
  String? returnReason;     // 退货原因
}
```

#### 5.3 供应商表（suppliers）

```dart
@collection
class SupplierModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true)
  String supplierId;        // 供应商ID
  
  String name;              // 供应商名称
  String category;          // 主营类目
  String contact;           // 联系方式
  
  // 评分
  double overallScore;      // 综合评分
  double deliveryScore;     // 发货速度
  double qualityScore;      // 质量评分
  double serviceScore;      // 服务评分
  
  // 统计数据
  int totalOrders;          // 总订单数
  int returnCount;          // 退货次数
  double returnRate;        // 退货率
  
  // 关联店铺
  List<String> storeIds;    // 服务的店铺列表
  
  DateTime createdAt;
  DateTime updatedAt;
}
```

#### 5.4 汇总数据表（summaries）

```dart
@collection
class SummaryModel {
  Id id = Isar.autoIncrement;
  
  @Index(unique: true, composite: [CompositeIndex('period')])
  String dateKey;           // 日期键：2026-04-18
  
  String period;            // day/week/month
  
  // 时间范围
  DateTime startDate;
  DateTime endDate;
  
  // 财务数据
  double totalSales;        // 总销售额
  double totalProfit;       // 总利润
  double avgProfitRate;     // 平均利润率
  double totalCost;         // 总成本
  
  // 订单数据
  int totalOrders;          // 总订单量
  int completedOrders;      // 已完成
  int pendingOrders;        // 待发货
  int abnormalOrders;       // 异常订单
  
  // 退货数据
  int returnOrders;         // 退货订单数
  double returnAmount;      // 退货金额
  double avgReturnRate;     // 平均退货率
  int pendingRefunds;       // 待处理退款
  
  // 对比数据
  double salesChange;       // 销售额变化%
  double profitChange;      // 利润变化%
  double ordersChange;      // 订单变化%
  
  DateTime createdAt;
  DateTime updatedAt;
}
```

### 🔗 表关系图

```
Store (店铺)
  ├─ 1:N ─▶ Order (订单)
  └─ M:N ─▶ Supplier (供应商)
              └─ 1:N ─▶ Order (通过订单关联)

Summary (汇总数据)
  └─ 聚合自 ─▶ Order + Store + Supplier
```

---

## 6. 状态管理架构

### 🏗️ Riverpod Provider 结构

```dart
// lib/core/providers/app_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

// ==================== 全局状态 ====================

/// 当前选中的店铺ID（null表示"全部店铺"）
final currentStoreProvider = StateProvider<String?>((ref) => null);

/// 时间范围选择
final summaryPeriodProvider = StateProvider<String>((ref) => 'day');

/// 数据刷新状态
final isRefreshingProvider = StateProvider<bool>((ref) => false);

// ==================== 店铺相关 ====================

/// 店铺列表
final storeListProvider = StateNotifierProvider<StoreListNotifier, List<StoreModel>>((ref) {
  return StoreListNotifier();
});

/// 当前店铺数据
final currentStoreDataProvider = Provider<StoreData>((ref) {
  final storeId = ref.watch(currentStoreProvider);
  if (storeId == null) {
    return ref.watch(aggregatedStoreDataFutureProvider).value ?? StoreData.empty();
  }
  return ref.watch(singleStoreDataProvider(storeId));
});

// ==================== 订单相关 ====================

/// 订单列表（支持店铺过滤）
final ordersProvider = FutureProvider.family<List<OrderModel>, String?>((ref, storeId) async {
  final repository = ref.watch(orderRepositoryProvider);
  if (storeId == null) {
    return await repository.getAllOrders();
  }
  return await repository.getOrdersByStore(storeId);
});

// ==================== 汇总分析 ====================

/// 汇总数据（核心）
final summaryDataProvider = FutureProvider<SummaryModel>((ref) async {
  final period = ref.watch(summaryPeriodProvider);
  final dateRange = _calculateDateRange(period);
  
  final aggregator = ref.watch(summaryAggregatorProvider);
  
  // 先尝试从缓存读取
  final cached = await ref.watch(summaryCacheProvider).getCached(
    dateKey: dateRange.start.toString().substring(0, 10),
    period: period,
  );
  
  if (cached != null) return cached;
  
  // 缓存未命中，重新计算
  final summary = await aggregator.aggregateAllStores(
    startDate: dateRange.start,
    endDate: dateRange.end,
    period: period,
  );
  
  // 保存到缓存
  await ref.watch(summaryCacheProvider).cache(summary);
  
  return summary;
});

/// 销售趋势数据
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

/// 店铺销售占比
final storeSalesPercentProvider = FutureProvider<List<StorePercent>>((ref) async {
  final stores = ref.watch(storeListProvider);
  final summaries = await Future.wait(
    stores.map((store) => ref.watch(storeSummaryProvider(store.id).future)),
  );
  
  final totalSales = summaries.fold<double>(0, (sum, s) => sum + s.totalSales);
  
  return summaries.map((summary) {
    final store = stores.firstWhere((s) => s.storeId == summary.storeId);
    return StorePercent(
      storeName: store.storeName,
      sales: summary.totalSales,
      percent: totalSales > 0 ? (summary.totalSales / totalSales * 100) : 0.0,
      color: _getStoreColor(store.id),
    );
  }).toList();
});

// ==================== 供应商相关 ====================

/// 供应商列表
final supplierListProvider = FutureProvider<List<SupplierModel>>((ref) async {
  final repository = ref.watch(supplierRepositoryProvider);
  return await repository.getAllSuppliers();
});

/// 供应商评分排行
final supplierRankingProvider = FutureProvider<List<SupplierModel>>((ref) async {
  final suppliers = await ref.watch(supplierListProvider.future);
  suppliers.sort((a, b) => b.overallScore.compareTo(a.overallScore));
  return suppliers.take(10).toList();
});

// ==================== 辅助函数 ====================

DateTimeRange _calculateDateRange(String period) {
  final now = DateTime.now();
  switch (period) {
    case 'day':
      return DateTimeRange(
        start: DateTime(now.year, now.month, now.day),
        end: now,
      );
    case 'week':
      return DateTimeRange(
        start: now.subtract(Duration(days: now.weekday - 1)),
        end: now,
      );
    case 'month':
      return DateTimeRange(
        start: DateTime(now.year, now.month, 1),
        end: now,
      );
    default:
      return DateTimeRange(start: now, end: now);
  }
}

Color _getStoreColor(int storeId) {
  const colors = [
    Color(0xFF10B981),
    Color(0xFF2563EB),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];
  return colors[storeId % colors.length];
}
```

### 🔄 数据聚合服务

```dart
// lib/domain/services/summary_aggregator.dart

class SummaryAggregator {
  final Isar _isar;
  
  /// 聚合所有店铺数据
  Future<SummaryModel> aggregateAllStores({
    required DateTime startDate,
    required DateTime endDate,
    required String period,
  }) async {
    // 1. 获取时间范围内的所有订单
    final orders = await _isar.orders
        .filter()
        .createdAtBetween(startDate, endDate)
        .findAll();
    
    // 2. 计算财务指标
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
    
    // 3. 计算订单指标
    final totalOrders = orders.length;
    final completedOrders = orders.where((o) => o.status == 'completed').length;
    final pendingOrders = orders.where((o) => o.status == 'pending').length;
    final abnormalOrders = orders.where((o) => 
        o.status == 'refunded' || o.refundStatus != null).length;
    
    // 4. 计算退货指标
    final returnOrders = orders.where((o) => o.isReturned).length;
    final returnAmount = orders.where((o) => o.isReturned)
        .fold<double>(0, (sum, o) => sum + (o.refundAmount ?? 0));
    final avgReturnRate = totalOrders > 0 
        ? (returnOrders / totalOrders * 100) 
        : 0.0;
    final pendingRefunds = orders.where((o) => 
        o.refundStatus == 'pending').length;
    
    // 5. 计算同比数据
    final previousPeriod = _getPreviousPeriod(startDate, endDate);
    final previousSummary = await _getSummaryForPeriod(previousPeriod);
    
    final salesChange = previousSummary.totalSales > 0
        ? ((totalSales - previousSummary.totalSales) / previousSummary.totalSales * 100)
        : 0.0;
    final profitChange = previousSummary.totalProfit > 0
        ? ((totalProfit - previousSummary.totalProfit) / previousSummary.totalProfit * 100)
        : 0.0;
    final ordersChange = previousSummary.totalOrders > 0
        ? ((totalOrders - previousSummary.totalOrders) / previousSummary.totalOrders * 100)
        : 0.0;
    
    // 6. 构建汇总数据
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
      ..salesChange = salesChange
      ..profitChange = profitChange
      ..ordersChange = ordersChange
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
  }
  
  /// 获取上一个周期的时间范围
  DateTimeRange _getPreviousPeriod(DateTime start, DateTime end) {
    final duration = end.difference(start);
    return DateTimeRange(
      start: start.subtract(duration),
      end: end.subtract(duration),
    );
  }
}
```

---

## 7. UI/UX设计规范

### 🎨 设计系统

#### 7.1 配色方案

```dart
// lib/core/theme/app_colors.dart

class AppColors {
  // 主色调
  static const primary = Color(0xFF2563EB);      // 科技蓝
  static const primaryLight = Color(0xFF60A5FA);
  static const primaryDark = Color(0xFF1D4ED8);
  
  // 状态色
  static const success = Color(0xFF10B981);      // 成功/增长
  static const warning = Color(0xFFF59E0B);      // 警告/注意
  static const error = Color(0xFFEF4444);        // 错误/异常
  static const info = Color(0xFF3B82F6);         // 信息
  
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
  
  // 店铺主题色（用于区分不同店铺）
  static const storeColors = [
    Color(0xFF10B981),  // 绿
    Color(0xFF2563EB),  // 蓝
    Color(0xFFF59E0B),  // 黄
    Color(0xFF8B5CF6),  // 紫
    Color(0xFFEC4899),  // 粉
  ];
}
```

#### 7.2 间距系统

```dart
class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}
```

#### 7.3 圆角规范

| 元素 | 圆角 | 示例 |
|------|------|------|
| 大卡片 | 12px | 数据卡片、图表容器 |
| 按钮 | 8px | 主按钮、次按钮 |
| 输入框 | 8px | 搜索框、表单 |
| 标签 | 16px（胶囊） | 状态标签、分类标签 |
| 头像 | 50%（圆形） | 用户头像、店铺图标 |

### 📐 布局规范

#### 7.4 三栏布局

```
┌─────────────────────────────────────────────┐
│  Logo  │  [🏪 店铺选择器]  [📅 时间] 🔔 👤 │  ← 顶部导航（72px）
├────────┼─────────────────────────────────────┤
│        │                                     │
│ 🏪 店铺│  ┌───────────────────────────┐     │
│  管理  │  │                           │     │
│        │  │    内容区（动态）          │     │
│ 📊 看板│  │                           │     │
│        │  │  根据选择显示不同内容      │     │
│ 🏭 供应│  │  - 单店铺数据看板         │     │
│        │  │  - 汇总分析面板           │     │
│ 📦 订单│  │  - 供应商管理             │     │
│        │  │  - 订单列表               │     │
│ 📸 采集│  └───────────────────────────┘     │
│        │                                     │
└────────┴─────────────────────────────────────┘
  240px              自适应宽度
```

#### 7.5 响应式设计

| 屏幕宽度 | 布局策略 | 卡片列数 |
|---------|---------|---------|
| < 1200px | 紧凑模式 | 2列 |
| 1200-1600px | 标准模式 | 4列 |
| > 1600px | 宽屏模式 | 4列（更大间距） |

### 🎯 核心组件设计

#### 7.6 数据卡片组件

```dart
// lib/core/widgets/metric_card.dart

class MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final double? changePercent;
  final VoidCallback? onTap;
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                Spacer(),
                if (changePercent != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
            SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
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

---

## 8. 核心技术实现

### 🔧 8.1 多店铺切换机制

```dart
// lib/features/store/widgets/store_switcher.dart

class StoreSwitcher extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(storeListProvider);
    final currentStore = ref.watch(currentStoreProvider);
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: DropdownButton<String?>(
        value: currentStore,
        isExpanded: true,
        underline: SizedBox(),
        items: [
          // 全部店铺
          DropdownMenuItem(
            value: null,
            child: Row(
              children: [
                Icon(Icons.store, color: AppColors.primary),
                SizedBox(width: 8),
                Text('全部店铺 (${stores.length})',
                  style: TextStyle(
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
                  SizedBox(width: 8),
                  Text(store.storeName),
                  Spacer(),
                  Text(
                    store.todaySales,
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
          
          // 记录用户行为
          Analytics.track('store_switch', {
            'store_id': value ?? 'all',
            'timestamp': DateTime.now().toIso8601String(),
          });
        },
      ),
    );
  }
}
```

### 📊 8.2 数据聚合算法优化

```dart
// lib/domain/services/optimized_aggregator.dart

class OptimizedAggregator {
  final Isar _isar;
  
  /// 使用数据库聚合函数（性能更优）
  Future<SummaryModel> aggregateWithDatabase({
    required DateTime startDate,
    required DateTime endDate,
    required String period,
  }) async {
    // 使用Isar的聚合函数（比遍历快10倍）
    final salesResult = await _isar.orders
        .filter()
        .createdAtBetween(startDate, endDate)
        .statusNotEqualTo('refunded')
        .amountProperty()
        .sum();
    
    final profitResult = await _isar.orders
        .filter()
        .createdAtBetween(startDate, endDate)
        .statusNotEqualTo('refunded')
        .profitProperty()
        .sum();
    
    final totalOrders = await _isar.orders
        .filter()
        .createdAtBetween(startDate, endDate)
        .count();
    
    final returnOrders = await _isar.orders
        .filter()
        .createdAtBetween(startDate, endDate)
        .isReturnedEqualTo(true)
        .count();
    
    return SummaryModel()
      ..totalSales = salesResult ?? 0.0
      ..totalProfit = profitResult ?? 0.0
      ..avgProfitRate = salesResult! > 0 
          ? (profitResult! / salesResult * 100) 
          : 0.0
      ..totalOrders = totalOrders
      ..returnOrders = returnOrders
      ..avgReturnRate = totalOrders > 0 
          ? (returnOrders / totalOrders * 100) 
          : 0.0;
  }
}
```

### 🔄 8.3 实时刷新机制

```dart
// lib/core/services/refresh_manager.dart

class RefreshManager {
  Timer? _autoRefreshTimer;
  final _controller = StreamController<bool>.broadcast();
  
  Stream<bool> get refreshStream => _controller.stream;
  
  /// 启动自动刷新
  void startAutoRefresh({
    Duration interval = const Duration(minutes: 5),
  }) {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      _controller.add(true);
    });
  }
  
  /// 手动刷新
  void triggerRefresh() {
    _controller.add(true);
  }
  
  /// 停止刷新
  void stop() {
    _autoRefreshTimer?.cancel();
  }
}

// 使用示例
final refreshManager = RefreshManager();

// 在Widget中监听
StreamBuilder<bool>(
  stream: refreshManager.refreshStream,
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      // 刷新数据
      ref.refresh(summaryDataProvider);
    }
    return DashboardContent();
  },
);
```

### 📤 8.4 Excel导出实现

```dart
// lib/features/summary/services/excel_export_service.dart

class ExcelExportService {
  Future<String> exportSummaryReport({
    required SummaryModel summary,
    required List<StoreModel> stores,
    required String period,
  }) async {
    final excel = Excel.createExcel();
    
    // Sheet 1: 汇总数据
    final summarySheet = excel['汇总数据'];
    _buildSummarySheet(summarySheet, summary, period);
    
    // Sheet 2: 店铺明细
    final storeSheet = excel['店铺明细'];
    _buildStoreDetailSheet(storeSheet, stores, summary.startDate, summary.endDate);
    
    // Sheet 3: 订单统计
    final orderSheet = excel['订单统计'];
    _buildOrderStatsSheet(orderSheet, summary);
    
    // Sheet 4: 退货分析
    final returnSheet = excel['退货分析'];
    _buildReturnAnalysisSheet(returnSheet, summary);
    
    // 保存文件
    final dir = await getApplicationDocumentsDirectory();
    final fileName = '店效通_汇总报表_${DateTime.now().toString().substring(0, 10)}.xlsx';
    final filePath = '${dir.path}/$fileName';
    
    final file = File(filePath);
    await file.writeAsBytes(excel.encode()!);
    
    return filePath;
  }
}
```

---

## 9. 性能优化方案

### ⚡ 优化策略矩阵

| 优化项 | 方法 | 效果 | 实施难度 |
|--------|------|------|---------|
| **数据缓存** | Isar本地缓存5分钟 | API调用减少80% | ⭐⭐ |
| **增量更新** | 只更新变化数据 | 刷新速度提升5倍 | ⭐⭐⭐ |
| **数据库索引** | 关键字段建索引 | 查询速度提升10倍 | ⭐ |
| **图表采样** | 大数据量时采样 | 渲染流畅度提升3倍 | ⭐⭐ |
| **懒加载** | 按需加载组件 | 启动速度提升3倍 | ⭐⭐ |
| **Isolate计算** | 后台线程计算 | UI不卡顿 | ⭐⭐⭐ |
| **图片缓存** | cached_network_image | 加载速度提升5倍 | ⭐ |
| **代码分割** | 延迟加载模块 | 首屏加载快50% | ⭐⭐⭐ |

### 💾 缓存策略详解

```dart
// lib/core/services/cache_strategy.dart

class CacheStrategy {
  /// 多级缓存策略
  Future<T> getWithCache<T>({
    required String key,
    required Future<T> Function() fetcher,
    Duration validity = const Duration(minutes: 5),
  }) async {
    // L1: 内存缓存（最快）
    final memoryCache = MemoryCache.getInstance().get<T>(key);
    if (memoryCache != null && !memoryCache.isExpired) {
      return memoryCache.data;
    }
    
    // L2: 数据库缓存（快）
    final dbCache = await DatabaseCache.get<T>(key);
    if (dbCache != null && !dbCache.isExpired(validity)) {
      // 回写到内存缓存
      MemoryCache.getInstance().set(key, dbCache);
      return dbCache.data;
    }
    
    // L3: 网络请求（慢）
    final data = await fetcher();
    
    // 写入两级缓存
    MemoryCache.getInstance().set(key, data);
    await DatabaseCache.set(key, data);
    
    return data;
  }
}
```

---

## 10. 开发路线图

### 📅 完整开发计划（12周）

#### Phase 1: 基础框架（第1-2周）

| 任务 | 时间 | 负责人 | 优先级 |
|------|------|--------|--------|
| 搭建Flutter项目 | 2天 | 开发 | P0 |
| 配置依赖库 | 1天 | 开发 | P0 |
| 设计数据库结构 | 2天 | 开发 | P0 |
| 实现店铺管理CRUD | 3天 | 开发 | P0 |
| 实现店铺选择器 | 2天 | 开发 | P0 |
| 接入拼多多API | 3天 | 开发 | P0 |

**交付物**：✅ 可添加/切换店铺，显示基础数据

---

#### Phase 2: 数据看板（第3-4周）

| 任务 | 时间 | 负责人 | 优先级 |
|------|------|--------|--------|
| 单店铺数据看板 | 4天 | 开发 | P0 |
| 数据卡片组件 | 2天 | 开发 | P0 |
| 销售趋势图 | 3天 | 开发 | P0 |
| 订单列表 | 2天 | 开发 | P0 |
| UI优化 | 2天 | 设计 | P1 |

**交付物**：✅ 单店铺完整数据看板

---

#### Phase 3: 汇总分析（第5-6周）

| 任务 | 时间 | 负责人 | 优先级 |
|------|------|--------|--------|
| 数据聚合服务 | 3天 | 开发 | P0 |
| 汇总面板UI | 3天 | 开发 | P0 |
| 财务/订单/退货卡片 | 3天 | 开发 | P0 |
| 店铺占比饼图 | 2天 | 开发 | P0 |
| 时间范围切换 | 2天 | 开发 | P1 |
| 手动刷新 | 1天 | 开发 | P1 |

**交付物**：✅ 多店铺汇总分析面板

---

#### Phase 4: 供应商CRM（第7-8周）

| 任务 | 时间 | 负责人 | 优先级 |
|------|------|--------|--------|
| 供应商CRUD | 3天 | 开发 | P0 |
| 评分系统 | 3天 | 开发 | P0 |
| 预警系统 | 2天 | 开发 | P1 |
| 供应商对比 | 2天 | 开发 | P1 |
| UI优化 | 2天 | 设计 | P1 |

**交付物**：✅ 供应商管理系统

---

#### Phase 5: 高级功能（第9-10周）

| 任务 | 时间 | 负责人 | 优先级 |
|------|------|--------|--------|
| 自动刷新 | 2天 | 开发 | P1 |
| Excel导出 | 3天 | 开发 | P1 |
| 预警通知 | 2天 | 开发 | P1 |
| 快捷键支持 | 2天 | 开发 | P2 |
| 性能优化 | 3天 | 开发 | P1 |

**交付物**：✅ 完整功能版本

---

#### Phase 6: 测试优化（第11-12周）

| 任务 | 时间 | 负责人 | 优先级 |
|------|------|--------|--------|
| 单元测试 | 3天 | 开发 | P1 |
| UI测试 | 2天 | 开发 | P1 |
| 性能测试 | 2天 | 开发 | P1 |
| 用户测试 | 3天 | 全员 | P0 |
| Bug修复 | 3天 | 开发 | P0 |
| 打包发布 | 2天 | 开发 | P0 |

**交付物**：✅ 正式发布版本

---

## 11. 商业计划

### 💰 盈利模式

| 版本 | 价格 | 功能 | 目标用户 |
|------|------|------|---------|
| **免费版** | ￥0 | 单店铺、基础功能 | 新手卖家（获客） |
| **专业版** | ￥128/月 | 多店铺、汇总分析、供应商 | 中小卖家（主力） |
| **企业版** | ￥399/月 | 无限店铺、团队协作、API | 大卖家/团队 |
| **买断版** | ￥999 | 永久使用（不含更新） | 价格敏感用户 |

### 📊 收入预测

| 时间 | 用户数 | 付费转化率 | 月收入 |
|------|--------|-----------|--------|
| 第3个月 | 500 | 10% | ￥6,400 |
| 第6个月 | 2,000 | 12% | ￥30,720 |
| 第12个月 | 5,000 | 15% | ￥96,000 |
| 第24个月 | 15,000 | 18% | ￥345,600 |

### 🎯 市场推广策略

1. **社群营销**：拼多多卖家群、电商论坛
2. **内容营销**：知乎、B站教程
3. **口碑传播**：免费试用期（7天专业版）
4. **合作推广**：与1688供应商合作
5. **SEO优化**：官网+博客

---

## 12. 风险评估

### ⚠️ 风险矩阵

| 风险 | 概率 | 影响 | 应对策略 |
|------|------|------|---------|
| **API限制** | 中 | 高 | 多账号轮换+缓存策略 |
| **竞争加剧** | 中 | 中 | 快速迭代+用户粘性 |
| **用户获取** | 高 | 高 | 免费策略+社群推广 |
| **技术难度** | 低 | 中 | 充分测试+容错机制 |
| **政策变化** | 低 | 高 | 关注平台规则+快速适配 |

---

## 📎 附录

### A. SVG预览图清单

| 文件 | 说明 | 路径 |
|------|------|------|
| [logo_design.svg](file:///d:/Project/ali_pdd/docs/logo_design.svg) | Logo设计 | 查看 |
| [ui_preview_summary_dashboard.svg](file:///d:/Project/ali_pdd/docs/ui_preview_summary_dashboard.svg) | 汇总分析面板 | 查看 |
| [ui_preview_store_management.svg](file:///d:/Project/ali_pdd/docs/ui_preview_store_management.svg) | 店铺管理 | 查看 |
| [ui_preview_single_store_dashboard.svg](file:///d:/Project/ali_pdd/docs/ui_preview_single_store_dashboard.svg) | 单店铺看板 | 查看 |
| [ui_preview_supplier.svg](file:///d:/Project/ali_pdd/docs/ui_preview_supplier.svg) | 供应商管理 | 查看 |

### B. 技术文档清单

| 文档 | 说明 | 路径 |
|------|------|------|
| product_analysis.md | 产品分析报告 | [查看](file:///d:/Project/ali_pdd/docs/product_analysis.md) |
| flutter_implementation_analysis.md | Flutter技术实现 | [查看](file:///d:/Project/ali_pdd/docs/flutter_implementation_analysis.md) |
| multi_store_management_plan.md | 多店铺管理方案 | [查看](file:///d:/Project/ali_pdd/docs/multi_store_management_plan.md) |
| summary_dashboard_implementation.md | 汇总面板实现 | [查看](file:///d:/Project/ali_pdd/docs/summary_dashboard_implementation.md) |
| image_collection_feature_analysis.md | 图片采集功能 | [查看](file:///d:/Project/ali_pdd/docs/image_collection_feature_analysis.md) |

---

> 📅 **文档版本**：v1.0  
> 🔄 **更新周期**：每两周更新  
> 👤 **维护者**：店效通开发团队

---

**🚀 店效通（ShopEff）- 让店铺运营更高效！**
