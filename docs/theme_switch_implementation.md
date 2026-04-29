# 🎨 店效通主题切换功能实现方案

> 📅 **创建日期**：2026年4月18日  
> 🎯 **功能**：浅色/深色主题自由切换

---

## 📋 功能概述

### 🎯 核心需求
- ✅ 支持浅色模式（Light Mode）和深色模式（Dark Mode）
- ✅ 一键切换，即时生效
- ✅ 记住用户选择（持久化）
- ✅ 跟随系统选项（可选）
- ✅ 两种主题下所有组件视觉一致

### 💡 使用场景

| 场景 | 推荐主题 | 原因 |
|------|---------|------|
| 白天办公 | 浅色模式 | 与环境光一致，清晰 |
| 夜间工作 | 深色模式 | 护眼，减少蓝光 |
| 户外强光 | 浅色模式 | 对比度高，易读 |
| 暗光环境 | 深色模式 | 不刺眼，舒适 |

---

## 🏗️ 技术架构

### 1. 主题配置定义

```dart
// lib/core/theme/app_themes.dart

import 'package:flutter/material.dart';

class AppThemes {
  // ==================== 浅色主题 ====================
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF2563EB),
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    cardColor: Colors.white,
    dividerColor: const Color(0xFFE2E8F0),
    
    // 文字颜色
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
    
    //  AppBar样式
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF0F172A),
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    
    // 卡片样式
    cardTheme: CardTheme(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
    ),
    
    // 按钮样式
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    
    // 输入框样式
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
      ),
    ),
  );

  // ==================== 深色主题 ====================
  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF3B82F6),
    scaffoldBackgroundColor: const Color(0xFF0F172A),
    cardColor: const Color(0xFF1E293B),
    dividerColor: const Color(0xFF334155),
    
    // 文字颜色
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
    
    // AppBar样式
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E293B),
      foregroundColor: Color(0xFFF8FAFC),
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    
    // 卡片样式
    cardTheme: CardTheme(
      color: const Color(0xFF1E293B),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF334155)),
      ),
    ),
    
    // 按钮样式
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    
    // 输入框样式
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E293B),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
      ),
    ),
  );
}
```

---

### 2. 主题状态管理（Riverpod）

```dart
// lib/core/providers/theme_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 主题模式枚举
enum ThemeModeType {
  light,  // 浅色模式
  dark,   // 深色模式
  system, // 跟随系统
}

/// 主题状态Notifier
class ThemeNotifier extends StateNotifier<ThemeModeType> {
  ThemeNotifier() : super(ThemeModeType.system) {
    _loadTheme();
  }

  static const String _themeKey = 'app_theme_mode';

  /// 加载保存的主题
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

  /// 保存主题
  Future<void> _saveTheme(ThemeModeType mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, mode.toString());
    } catch (e) {
      print('保存主题失败: $e');
    }
  }

  /// 切换主题
  void toggleTheme() {
    final newMode = state == ThemeModeType.light 
        ? ThemeModeType.dark 
        : ThemeModeType.light;
    state = newMode;
    _saveTheme(newMode);
  }

  /// 设置主题
  void setTheme(ThemeModeType mode) {
    state = mode;
    _saveTheme(mode);
  }

  /// 获取Flutter的ThemeMode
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

/// Provider
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeModeType>((ref) {
  return ThemeNotifier();
});

/// 便捷访问：当前是否为深色模式
final isDarkModeProvider = Provider<bool>((ref) {
  final themeMode = ref.watch(themeProvider);
  return themeMode == ThemeModeType.dark;
});
```

---

### 3. 主题切换按钮组件

```dart
// lib/core/widgets/theme_switcher.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';

/// 主题切换按钮（放在顶部导航栏）
class ThemeSwitcher extends ConsumerWidget {
  const ThemeSwitcher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeModeType.dark;
    
    return Tooltip(
      message: isDark ? '切换到浅色模式' : '切换到深色模式',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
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
            
            // 显示提示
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
      ),
    );
  }
}

/// 主题切换下拉菜单（设置页面使用）
class ThemeModeDropdown extends ConsumerWidget {
  const ThemeModeDropdown({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    
    return DropdownButtonFormField<ThemeModeType>(
      value: themeMode,
      decoration: const InputDecoration(
        labelText: '主题模式',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.palette_outlined),
      ),
      items: const [
        DropdownMenuItem(
          value: ThemeModeType.light,
          child: Row(
            children: [
              Icon(Icons.light_mode, color: Colors.orange),
              SizedBox(width: 8),
              Text('浅色模式'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: ThemeModeType.dark,
          child: Row(
            children: [
              Icon(Icons.dark_mode, color: Colors.blue),
              SizedBox(width: 8),
              Text('深色模式'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: ThemeModeType.system,
          child: Row(
            children: [
              Icon(Icons.settings_brightness, color: Colors.grey),
              SizedBox(width: 8),
              Text('跟随系统'),
            ],
          ),
        ),
      ],
      onChanged: (value) {
        if (value != null) {
          ref.read(themeProvider.notifier).setTheme(value);
        }
      },
    );
  }
}
```

---

### 4. 在主应用中集成

```dart
// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_themes.dart';
import 'core/providers/theme_provider.dart';
import 'features/home/home_screen.dart';

void main() {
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
    final themeMode = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    
    return MaterialApp(
      title: '店效通 ShopEff',
      debugShowCheckedModeBanner: false,
      
      // 主题配置
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeNotifier.themeMode,
      
      home: const HomeScreen(),
    );
  }
}
```

---

### 5. 顶部导航栏集成

```dart
// lib/features/home/widgets/app_header.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/theme_switcher.dart';

class AppHeader extends ConsumerWidget implements PreferredSizeWidget {
  const AppHeader({Key? key}) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
          ),
        ),
      ),
      child: Row(
        children: [
          // Logo
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // Logo图标
                Icon(Icons.store, color: Color(0xFF2563EB), size: 28),
                SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '店效通',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ShopEff',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Spacer(),
          
          // 主题切换按钮
          const ThemeSwitcher(),
          
          // 其他按钮...
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
```

---

## 🎨 主题配色对比表

### 核心颜色映射

| UI元素 | 浅色模式 | 深色模式 | 用途 |
|--------|---------|---------|------|
| **背景** | `#F8FAFC` | `#0F172A` | 页面底色 |
| **卡片** | `#FFFFFF` | `#1E293B` | 卡片容器 |
| **主色** | `#2563EB` | `#3B82F6` | 品牌色、按钮 |
| **成功** | `#10B981` | `#10B981` | 增长、完成 |
| **警告** | `#F59E0B` | `#F59E0B` | 注意、待处理 |
| **错误** | `#EF4444` | `#EF4444` | 异常、退货 |
| **文字主** | `#0F172A` | `#F8FAFC` | 主要文字 |
| **文字次** | `#64748B` | `#94A3B8` | 次要文字 |
| **边框** | `#E2E8F0` | `#334155` | 分割线、边框 |
| **输入框** | `#F1F5F9` | `#1E293B` | 表单背景 |

### 状态颜色（两种模式通用）

| 状态 | 颜色 | 色值 | 使用场景 |
|------|------|------|---------|
| ✅ 正常/增长 | 绿色 | `#10B981` | 销售额上升、订单完成 |
| ⚠️ 警告/注意 | 黄色 | `#F59E0B` | 待发货、退货率偏高 |
| ❌ 异常/下降 | 红色 | `#EF4444` | 异常订单、高退货率 |
| ℹ️ 信息/中性 | 蓝色 | `#2563EB` | 待处理、操作按钮 |

---

## 📱 UI效果预览

### 浅色模式 vs 深色模式对比

| 组件 | 浅色模式 | 深色模式 |
|------|---------|---------|
| **导航栏** | 白色背景 + 深色文字 | 深蓝灰背景 + 浅色文字 |
| **数据卡片** | 白色卡片 + 浅色阴影 | 深蓝灰卡片 + 深色边框 |
| **图标背景** | 浅色底（如`#EFF6FF`） | 深色底（如`#1E3A8A`） |
| **按钮** | 蓝色按钮 + 白色文字 | 亮蓝按钮 + 白色文字 |
| **图表** | 深色线条 + 浅色网格 | 亮色线条 + 深色网格 |

---

## 🔧 组件适配指南

### 如何让你的组件支持主题切换

#### ❌ 错误做法（硬编码颜色）

```dart
Container(
  color: Colors.white,  // 固定白色，深色模式下会很刺眼
  child: Text(
    '销售额',
    style: TextStyle(color: Colors.black),  // 固定黑色
  ),
)
```

#### ✅ 正确做法（使用Theme）

```dart
Container(
  color: Theme.of(context).cardColor,  // 自动适配
  child: Text(
    '销售额',
    style: TextStyle(
      color: Theme.of(context).colorScheme.onSurface,  // 自动适配
    ),
  ),
)
```

### 常用Theme属性速查

```dart
// 背景色
Theme.of(context).scaffoldBackgroundColor

// 卡片色
Theme.of(context).cardColor

// 主要文字色
Theme.of(context).colorScheme.onSurface

// 次要文字色
Theme.of(context).colorScheme.onSurface.withOpacity(0.6)

// 主色调
Theme.of(context).colorScheme.primary

// 分割线颜色
Theme.of(context).dividerColor

// 强调色
Theme.of(context).colorScheme.secondary
```

---

## 💾 数据持久化

### SharedPreferences存储

```dart
// 存储位置
// Windows: %APPDATA%/店效通/shared_preferences.json

// 存储内容
{
  "app_theme_mode": "ThemeModeType.dark"  // 或 light/system
}
```

### 首次启动逻辑

```dart
// 1. 读取存储的主题
final savedTheme = prefs.getString('app_theme_mode');

// 2. 如果有存储，使用存储的
if (savedTheme != null) {
  return ThemeModeType.values.firstWhere(
    (e) => e.toString() == savedTheme,
  );
}

// 3. 如果没有，跟随系统
return ThemeModeType.system;
```

---

## 🎯 用户体验优化

### 1. 平滑过渡动画

```dart
// MaterialApp中配置
MaterialApp(
  themeAnimationDuration: const Duration(milliseconds: 300),
  themeAnimationCurve: Curves.easeInOut,
  // ...
)
```

### 2. 切换提示

```dart
// 切换时显示SnackBar
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Row(
      children: [
        Icon(isDark ? Icons.light_mode : Icons.dark_mode),
        SizedBox(width: 8),
        Text(isDark ? '已切换到浅色模式' : '已切换到深色模式'),
      ],
    ),
    duration: const Duration(seconds: 1),
    behavior: SnackBarBehavior.floating,
  ),
);
```

### 3. 快捷键支持

```dart
// Ctrl+Shift+D 切换深色模式
KeyboardListener(
  focusNode: FocusNode(),
  onKeyEvent: (event) {
    if (event.isKeyPressed(LogicalKeyboardKey.control) &&
        event.isKeyPressed(LogicalKeyboardKey.shift) &&
        event.logicalKey == LogicalKeyboardKey.keyD) {
      ref.read(themeProvider.notifier).toggleTheme();
    }
  },
  child: // ...
)
```

---

## 📊 测试清单

### 功能测试

- [ ] 点击按钮能切换主题
- [ ] 切换后所有页面都生效
- [ ] 重启应用后记住选择
- [ ] 跟随系统模式正常工作
- [ ] 切换动画流畅

### UI测试

- [ ] 浅色模式下文字清晰可读
- [ ] 深色模式下不刺眼
- [ ] 卡片边框线在两种模式下都可见
- [ ] 图标颜色适配正确
- [ ] 图表颜色适配正确
- [ ] 按钮状态正常

### 边界测试

- [ ] 快速点击不会卡顿
- [ ] 切换过程中中断不会出错
- [ ] SharedPreferences损坏时能恢复默认
- [ ] 系统主题变化时响应正确

---

## 🚀 实施步骤

### Phase 1: 基础实现（1天）

1. ✅ 创建主题配置文件
2. ✅ 实现Riverpod状态管理
3. ✅ 创建切换按钮组件
4. ✅ 集成到主应用

### Phase 2: 组件适配（2天）

1. ✅ 检查所有页面组件
2. ✅ 替换硬编码颜色为Theme
3. ✅ 测试深色模式效果
4. ✅ 修复视觉问题

### Phase 3: 优化完善（1天）

1. ✅ 添加切换动画
2. ✅ 添加切换提示
3. ✅ 实现快捷键
4. ✅ 完善设置页面

---

## 📝 使用文档

### 用户操作指南

1. **快捷切换**
   - 点击顶部导航栏的 🌙/☀️ 图标
   - 或使用快捷键 `Ctrl+Shift+D`

2. **设置页面切换**
   - 点击右上角设置图标 ⚙️
   - 找到"主题模式"选项
   - 选择：浅色 / 深色 / 跟随系统

3. **自动保存**
   - 切换后自动保存
   - 下次启动自动应用

### 开发者指南

```dart
// 在组件中使用主题色
Container(
  color: Theme.of(context).cardColor,  // ✅
)

// 判断当前是否为深色模式
final isDark = Theme.of(context).brightness == Brightness.dark;

// 监听主题变化
final themeMode = ref.watch(themeProvider);
```

---

## 🎨 SVG预览图

### 浅色模式预览
[查看 ui_preview_summary_dashboard.svg](file:///d:/Project/ali_pdd/docs/ui_preview_summary_dashboard.svg)

### 深色模式预览
[查看 ui_preview_dark_theme.svg](file:///d:/Project/ali_pdd/docs/ui_preview_dark_theme.svg)

---

## 🔗 相关文档

- [UI方案对比](file:///d:/Project/ali_pdd/docs/ui_design_comparison.md)
- [完整分析报告](file:///d:/Project/ali_pdd/docs/complete_analysis_and_implementation.md)
- [UI设计规范](file:///d:/Project/ali_pdd/docs/complete_analysis_and_implementation.md#7-uiux设计规范)

---

> 💡 **提示**：建议先实现浅色模式，完成后再适配深色模式，逐步测试确保视觉效果。
