import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'package:intl/intl.dart';

// ================ 主函数 ================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WindowConfig.initWindow();
  runApp(const ShopEffApp());
}

// ================ 应用类 ================
class ShopEffApp extends StatefulWidget {
  const ShopEffApp({super.key});

  @override
  State<ShopEffApp> createState() => _ShopEffAppState();
}

class _ShopEffAppState extends State<ShopEffApp> {
  bool _isDarkMode = false;
  ThemeColor _themeColor = ThemeColor.blue;

  void updateTheme({bool? isDarkMode, ThemeColor? themeColor}) {
    setState(() {
      if (isDarkMode != null) _isDarkMode = isDarkMode;
      if (themeColor != null) _themeColor = themeColor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '店效通 ShopEff',
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      theme: AppTheme.getLightTheme(_themeColor),
      darkTheme: AppTheme.getDarkTheme(_themeColor),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: MainScreen(
        isDarkMode: _isDarkMode,
        themeColor: _themeColor,
        onThemeChanged: updateTheme,
      ),
    );
  }
}

// ================ 主题颜色枚举 ================
enum ThemeColor {
  blue,
  green,
  purple,
  orange,
  teal,
}

extension ThemeColorExtension on ThemeColor {
  String get name {
    return switch (this) {
      ThemeColor.blue => '蓝色',
      ThemeColor.green => '绿色',
      ThemeColor.purple => '紫色',
      ThemeColor.orange => '橙色',
      ThemeColor.teal => '青色',
    };
  }

  Color get primaryColor {
    return switch (this) {
      ThemeColor.blue => const Color(0xFF2563EB),
      ThemeColor.green => const Color(0xFF10B981),
      ThemeColor.purple => const Color(0xFF8B5CF6),
      ThemeColor.orange => const Color(0xFFF59E0B),
      ThemeColor.teal => const Color(0xFF14B8A6),
    };
  }

  Color get secondaryColor {
    return switch (this) {
      ThemeColor.blue => const Color(0xFF60A5FA),
      ThemeColor.green => const Color(0xFF34D399),
      ThemeColor.purple => const Color(0xFFA78BFA),
      ThemeColor.orange => const Color(0xFFFBBF24),
      ThemeColor.teal => const Color(0xFF2DD4BF),
    };
  }

  IconData get icon {
    return switch (this) {
      ThemeColor.blue => Icons.store,
      ThemeColor.green => Icons.eco,
      ThemeColor.purple => Icons.auto_awesome,
      ThemeColor.orange => Icons.trending_up,
      ThemeColor.teal => Icons.dashboard,
    };
  }
}

// ================ 窗口配置 ================
class WindowConfig {
  static const Size defaultSize = Size(1400, 900);
  static const Size minSize = Size(1200, 700);

  static Future<void> initWindow() async {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      size: defaultSize,
      minimumSize: minSize,
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.hidden,
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  static Future<void> minimize() async {
    try {
      await windowManager.minimize();
    } catch (e) {
      debugPrint('Failed to minimize window: $e');
    }
  }

  static Future<void> toggleMaximize() async {
    try {
      final isMaximized = await windowManager.isMaximized();
      if (isMaximized) {
        await windowManager.unmaximize();
      } else {
        await windowManager.maximize();
      }
    } catch (e) {
      debugPrint('Failed to toggle maximize window: $e');
    }
  }

  static Future<void> close() async {
    try {
      await windowManager.close();
    } catch (e) {
      debugPrint('Failed to close window: $e');
    }
  }
}

// ================ 主题配置 ================
class AppTheme {
  // 文本颜色
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textLight = Colors.white;

  // 状态色
  static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFEF4444);

  // 边框和阴影
  static const double borderRadius = 12.0;
  static const double elevation = 2.0;

  // 间距
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;

  static ThemeData getLightTheme(ThemeColor themeColor) {
    final primaryColor = themeColor.primaryColor;
    final secondaryColor = themeColor.secondaryColor;

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        error: errorColor,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      cardColor: Colors.white,
      dividerColor: const Color(0xFFE2E8F0),

      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: textLight,
        elevation: elevation,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: textLight,
        ),
        iconTheme: const IconThemeData(color: textLight),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimaryLight,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textPrimaryLight,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: textPrimaryLight),
        bodyMedium: TextStyle(fontSize: 14, color: textSecondaryLight),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: elevation,
          padding: const EdgeInsets.symmetric(
            horizontal: spacingMedium,
            vertical: spacingSmall,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),

      cardTheme: CardThemeData(
        elevation: elevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
      ),
    );
  }

  static ThemeData getDarkTheme(ThemeColor themeColor) {
    final primaryColor = themeColor.primaryColor;
    final secondaryColor = themeColor.secondaryColor;

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        error: errorColor,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      cardColor: const Color(0xFF1E293B),
      dividerColor: const Color(0xFF334155),

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[900],
        foregroundColor: textLight,
        elevation: elevation,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: textLight,
        ),
        iconTheme: const IconThemeData(color: textLight),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.white),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.grey),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: elevation,
          padding: const EdgeInsets.symmetric(
            horizontal: spacingMedium,
            vertical: spacingSmall,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),

      cardTheme: CardThemeData(
        elevation: elevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

// ================ 自定义标题栏 ================
class CustomTitleBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double height;

  const CustomTitleBar({
    super.key,
    required this.title,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.height = 40.0,
  });

  @override
  State<CustomTitleBar> createState() => _CustomTitleBarState();

  @override
  Size get preferredSize => Size.fromHeight(height);
}

class _CustomTitleBarState extends State<CustomTitleBar> with WindowListener {
  bool _isMaximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _init();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  void _init() async {
    _isMaximized = await windowManager.isMaximized();
    setState(() {});
  }

  @override
  void onWindowMaximize() {
    setState(() => _isMaximized = true);
  }

  @override
  void onWindowUnmaximize() {
    setState(() => _isMaximized = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = widget.backgroundColor ?? theme.colorScheme.surface;
    final foregroundColor = widget.foregroundColor ?? theme.colorScheme.onSurface;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // 应用图标
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Icon(
              Icons.storefront,
              size: 20,
              color: foregroundColor,
            ),
          ),

          // 标题（可拖动区域）
          Expanded(
            child: GestureDetector(
              onDoubleTap: () => WindowConfig.toggleMaximize(),
              child: DragToMoveArea(
                child: Center(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      color: foregroundColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),

          // 自定义操作按钮
          if (widget.actions != null) ...widget.actions!,

          // 窗口控制按钮
          _buildWindowButton(
            icon: Icons.minimize,
            onPressed: WindowConfig.minimize,
            foregroundColor: foregroundColor,
            tooltip: '最小化',
          ),
          _buildWindowButton(
            icon: _isMaximized ? Icons.crop_square : Icons.crop_7_5,
            onPressed: WindowConfig.toggleMaximize,
            foregroundColor: foregroundColor,
            tooltip: _isMaximized ? '还原' : '最大化',
          ),
          _buildWindowButton(
            icon: Icons.close,
            onPressed: WindowConfig.close,
            foregroundColor: foregroundColor,
            hoverColor: Colors.red,
            tooltip: '关闭',
          ),
        ],
      ),
    );
  }

  Widget _buildWindowButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color foregroundColor,
    Color? hoverColor,
    String? tooltip,
  }) {
    return Tooltip(
      message: tooltip ?? '',
      child: SizedBox(
        width: 46,
        height: double.infinity,
        child: InkWell(
          onTap: onPressed,
          hoverColor: hoverColor ?? Colors.black12,
          child: Icon(
            icon,
            size: 16,
            color: foregroundColor,
          ),
        ),
      ),
    );
  }
}

// ================ 主屏幕（带侧边栏导航） ================
class MainScreen extends StatefulWidget {
  final bool isDarkMode;
  final ThemeColor themeColor;
  final Function({bool? isDarkMode, ThemeColor? themeColor}) onThemeChanged;

  const MainScreen({
    super.key,
    required this.isDarkMode,
    required this.themeColor,
    required this.onThemeChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 5; // 默认选中"汇总分析"（index 5）
  int _selectedShopIndex = 0; // 默认选中第一个店铺（旗舰店A）
  bool _showThemeSelector = false;

  // 导航菜单项（与侧边栏_buildNavItem中的7项对应）
  final List<String> _navTitles = [
    '店铺管理',
    '数据看板',
    '供应商管理',
    '订单管理',
    '商品采集',
    '利润分析',
    '汇总分析',
    '预警中心',
  ];

  // 店铺列表
  final List<Map<String, String>> _shops = [
    {'name': '🏆 旗舰店A', 'sales': '¥52k'},
    {'name': '🏪 专营店B', 'sales': '¥38k'},
    {'name': '🏪 专营店C', 'sales': '¥25k'},
  ];

  void _toggleTheme() {
    widget.onThemeChanged(isDarkMode: !widget.isDarkMode);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已切换到${widget.isDarkMode ? '亮色' : '暗色'}主题'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleThemeSelector() {
    setState(() => _showThemeSelector = !_showThemeSelector);
  }

  void _selectThemeColor(ThemeColor color) {
    widget.onThemeChanged(themeColor: color);
    setState(() => _showThemeSelector = false);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已切换到${color.name}主题'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _selectShop(int index) {
    setState(() => _selectedShopIndex = index);
    // 显示店铺切换提示
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已切换到${_shops[index]['name']}'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = widget.isDarkMode;

    return Scaffold(
      appBar: CustomTitleBar(
        title: '店效通 ShopEff',
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
        height: 36,
        actions: [
          IconButton(
            icon: Icon(widget.themeColor.icon, size: 16),
            tooltip: '选择主题颜色',
            onPressed: _toggleThemeSelector,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode, size: 16),
            tooltip: '切换亮暗主题',
            onPressed: _toggleTheme,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
      body: Row(
        children: [
          // 窄侧边栏导航
          _buildSidebar(theme),
          // 主内容区
          Expanded(
            child: Column(
              children: [
                // 顶部选择器
                _buildTopBar(theme),
                // 主内容
                Expanded(
                  child: Stack(
                    children: [
                      _buildContent(theme),
                      if (_showThemeSelector) _buildThemeSelector(theme),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(ThemeData theme) {
    final isDark = widget.isDarkMode;
    
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          // 店铺选择下拉框
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.primary, width: 1.5),
                borderRadius: BorderRadius.circular(8),
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: '全部店铺 (5)',
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  items: const [
                    DropdownMenuItem(value: '全部店铺 (5)', child: Text('🏪 全部店铺 (5)')),
                    DropdownMenuItem(value: '旗舰店A', child: Text('🏆 旗舰店A')),
                    DropdownMenuItem(value: '专营店B', child: Text('🏪 专营店B')),
                    DropdownMenuItem(value: '专营店C', child: Text('🏪 专营店C')),
                  ],
                  onChanged: (value) {},
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // 时间范围选择
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(8),
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: '今日',
                  isExpanded: true,
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  items: const [
                    DropdownMenuItem(value: '今日', child: Text('📅 今日')),
                    DropdownMenuItem(value: '本周', child: Text('📅 本周')),
                    DropdownMenuItem(value: '本月', child: Text('📅 本月')),
                  ],
                  onChanged: (value) {},
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // 刷新按钮
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('刷新'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
          const SizedBox(width: 12),
          // 导出按钮
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.download, size: 16),
            label: const Text('导出'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
          const Spacer(),
          // 通知铃铛
          IconButton(
            icon: const Icon(Icons.notifications_none, size: 22),
            onPressed: () {},
            tooltip: '通知',
          ),
          const SizedBox(width: 8),
          // 用户头像
          CircleAvatar(
            radius: 18,
            backgroundColor: theme.colorScheme.primary,
            child: const Text(
              '张',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(ThemeData theme) {
    final isDark = widget.isDarkMode;

    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        border: Border(
          right: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Column(
        children: [
          // Logo区域
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '店效通',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'ShopEff',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.grey : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // 店铺选择区
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '店铺管理',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey : const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _buildShopItem('🏆 旗舰店A', '¥52k', _selectedShopIndex == 0, isDark, theme, () => _selectShop(0)),
                _buildShopItem('🏪 专营店B', '¥38k', _selectedShopIndex == 1, isDark, theme, () => _selectShop(1)),
                _buildShopItem('🏪 专营店C', '¥25k', _selectedShopIndex == 2, isDark, theme, () => _selectShop(2)),
              ],
            ),
          ),
          
          // 导航菜单
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildNavItem(Icons.dashboard, '数据看板', 0, isDark, theme),
                _buildNavItem(Icons.inventory_2, '供应商管理', 1, isDark, theme),
                _buildNavItem(Icons.shopping_bag, '订单管理', 2, isDark, theme),
                _buildNavItem(Icons.camera_alt, '商品采集', 3, isDark, theme),
                _buildNavItem(Icons.account_balance_wallet, '利润分析', 4, isDark, theme),
                _buildNavItem(Icons.analytics, '汇总分析', 5, isDark, theme),
                _buildNavItem(Icons.warning_amber, '预警中心', 6, isDark, theme),
              ],
            ),
          ),
          
          // 底部版本信息
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'v1.0.0',
              style: TextStyle(
                color: isDark ? Colors.grey : const Color(0xFF94A3B8),
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildShopItem(String name, String sales, bool isSelected, bool isDark, ThemeData theme, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFF0FDF4))
              : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? theme.colorScheme.primary
                    : (isDark ? Colors.white : const Color(0xFF0F172A)),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            Text(
              sales,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildNavItem(IconData icon, String title, int index, bool isDark, ThemeData theme) {
    final isSelected = _currentIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF))
                : null,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? theme.colorScheme.primary
                    : (isDark ? Colors.grey : const Color(0xFF64748B)),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : (isDark ? Colors.white : const Color(0xFF0F172A)),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    return IndexedStack(
      index: _currentIndex,
      children: [
        DashboardScreen(themeColor: widget.themeColor, isDarkMode: widget.isDarkMode),
        SupplierScreen(isDarkMode: widget.isDarkMode),
        OrderScreen(isDarkMode: widget.isDarkMode),
        Container(), // 商品采集（占位）
        Container(), // 利润分析（占位）
        SummaryScreen(themeColor: widget.themeColor, isDarkMode: widget.isDarkMode),
        Container(), // 预警中心（占位）
      ],
    );
  }

  Widget _buildThemeSelector(ThemeData theme) {
    return Positioned(
      top: 50,
      right: 10,
      child: Card(
        margin: const EdgeInsets.all(AppTheme.spacingMedium),
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppTheme.spacingMedium),
                child: Text(
                  '选择主题颜色',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Wrap(
                spacing: AppTheme.spacingSmall,
                runSpacing: AppTheme.spacingSmall,
                children: ThemeColor.values.map((color) {
                  final isSelected = color == widget.themeColor;
                  return InkWell(
                    onTap: () => _selectThemeColor(color),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: color.primaryColor,
                        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 2)
                            : null,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: color.primaryColor.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(color.icon, color: Colors.white),
                          const SizedBox(height: 4),
                          Text(
                            color.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================ 数据看板页面 ================
class DashboardScreen extends StatelessWidget {
  final ThemeColor themeColor;
  final bool isDarkMode;

  const DashboardScreen({
    super.key,
    required this.themeColor,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = isDarkMode;

    return Container(
      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 页面标题和统计信息
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '多店铺汇总分析',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '数据范围：全部5个店铺 | 统计周期：今日 | 最后更新：2026-04-19 14:30',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 财务指标标题
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '📊 财务指标',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),

            // 第一行指标卡片(4列) - 财务指标
            _buildMetricRow(isDark, row: 1),
            const SizedBox(height: 20),

            // 订单指标标题
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '📦 订单指标',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),

            // 第二行指标卡片(4列) - 订单指标
            _buildMetricRow(isDark, row: 2),
            const SizedBox(height: 20),

            // 退货指标标题
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '↩️ 退货指标',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),

            // 第三行指标卡片(4列) - 退货指标
            _buildMetricRow(isDark, row: 3),
            const SizedBox(height: 20),

            // 图表区域标题
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '📈 数据趋势',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),

            // 图表区域
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 折线图
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 280,
                    child: Card(
                      elevation: 0,
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '销售趋势（近7天）',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '4/12 - 4/18',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.grey : const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.show_chart, size: 64, color: theme.colorScheme.primary),
                                    const SizedBox(height: 12),
                                    Text(
                                      '销售趋势折线图',
                                      style: TextStyle(
                                        color: isDark ? Colors.grey : const Color(0xFF64748B),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _buildChartLabel('80k', isDark),
                                        const SizedBox(width: 40),
                                        _buildChartLabel('120k', isDark),
                                        const SizedBox(width: 40),
                                        _buildChartLabel('150k', isDark),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                // 环形图
                Expanded(
                  child: SizedBox(
                    height: 280,
                    child: Card(
                      elevation: 0,
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '店铺销售占比',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: Center(
                                child: SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.donut_large, size: 60, color: theme.colorScheme.primary),
                                      const SizedBox(height: 12),
                                      _buildLegendItem(const Color(0xFF10B981), '旗舰店A', '40%'),
                                      const SizedBox(height: 6),
                                      _buildLegendItem(const Color(0xFFF59E0B), '专营店B', '29%'),
                                      const SizedBox(height: 6),
                                      _buildLegendItem(const Color(0xFFFBBF24), '专营店C', '19%'),
                                      const SizedBox(height: 6),
                                      _buildLegendItem(const Color(0xFF8B5CF6), '新店D', '8%'),
                                      const SizedBox(height: 6),
                                      _buildLegendItem(const Color(0xFFEC4899), '测试店E', '4%'),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartLabel(String label, bool isDark) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        color: isDark ? Colors.grey : const Color(0xFF64748B),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String name, String percent) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$name $percent',
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildMetricRow(bool isDark, {required int row}) {
    final List<Widget> cards = _buildCardsForRow(isDark, row);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 16),
        Expanded(child: cards[1]),
        const SizedBox(width: 16),
        Expanded(child: cards[2]),
        const SizedBox(width: 16),
        Expanded(child: cards[3]),
      ],
    );
  }

  List<CompactMetricCard> _buildCardsForRow(bool isDark, int row) {
    if (row == 1) {
      return [
        CompactMetricCard(
          icon: Icons.attach_money,
          iconBgColor: const Color(0xFFE8F5E9),
          value: '¥131,590',
          valueColor: const Color(0xFF10B981),
          changePercent: 15.2,
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.payments,
          iconBgColor: const Color(0xFFE8F5E9),
          value: '¥31,020',
          valueColor: const Color(0xFF10B981),
          changePercent: 12.8,
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.percent,
          iconBgColor: const Color(0xFFFFF8E1),
          value: '23.6%',
          valueColor: const Color(0xFFF59E0B),
          changePercent: 1.5,
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.account_balance_wallet,
          iconBgColor: const Color(0xFFFFEBEE),
          value: '¥100,570',
          valueColor: const Color(0xFFEF4444),
          changePercent: 16.3,
          isDark: isDark,
        ),
      ];
    } else if (row == 2) {
      return [
        CompactMetricCard(
          icon: Icons.shopping_bag,
          iconBgColor: const Color(0xFFE3F2FD),
          value: '3,238',
          valueColor: const Color(0xFF2563EB),
          changePercent: 10.5,
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.check_circle,
          iconBgColor: const Color(0xFFE8F5E9),
          value: '2,456',
          valueColor: const Color(0xFF10B981),
          subtitle: '75.8%',
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.local_shipping,
          iconBgColor: const Color(0xFFFFF8E1),
          value: '623',
          valueColor: const Color(0xFFF59E0B),
          subtitle: '19.2%',
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.warning_amber,
          iconBgColor: const Color(0xFFFFEBEE),
          value: '159',
          valueColor: const Color(0xFFEF4444),
          subtitle: '4.9%',
          isDark: isDark,
          showWarningIcon: true,
        ),
      ];
    } else {
      return [
        CompactMetricCard(
          icon: Icons.undo,
          iconBgColor: const Color(0xFFFFEBEE),
          value: '287',
          valueColor: const Color(0xFFEF4444),
          changePercent: 8.3,
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.money_off,
          iconBgColor: const Color(0xFFFFEBEE),
          value: '¥18,450',
          valueColor: const Color(0xFFEF4444),
          subtitle: '14.0%',
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.trending_down,
          iconBgColor: const Color(0xFFFFF8E1),
          value: '8.9%',
          valueColor: const Color(0xFFF59E0B),
          changePercent: -0.5,
          isDark: isDark,
        ),
        CompactMetricCard(
          icon: Icons.pending_actions,
          iconBgColor: const Color(0xFFE3F2FD),
          value: '45',
          valueColor: const Color(0xFF2563EB),
          isDark: isDark,
        ),
      ];
    }
  }

  Widget _buildLegendDot(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

// ================ 紧凑型指标卡片组件 ================
class CompactMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final String value;
  final Color valueColor;
  final String? subtitle;
  final double? changePercent;
  final bool isDark;
  final bool showWarningIcon;

  const CompactMetricCard({
    super.key,
    required this.icon,
    required this.iconBgColor,
    required this.value,
    required this.valueColor,
    this.subtitle,
    this.changePercent,
    required this.isDark,
    this.showWarningIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: valueColor, size: 20),
              ),
              if (showWarningIcon) ...[
                const Spacer(),
                Icon(Icons.warning_amber_rounded, color: AppTheme.errorColor, size: 18),
              ],
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
          if (changePercent != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  Icon(
                    changePercent! > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 12,
                    color: changePercent! > 0 ? AppTheme.successColor : AppTheme.errorColor,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${changePercent!.abs().toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 11,
                      color: changePercent! > 0 ? AppTheme.successColor : AppTheme.errorColor,
                    ),
                  ),
                ],
              ),
            )
          else if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.grey : const Color(0xFF94A3B8),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ================ 店铺管理页面 ================
class StoreManagementScreen extends StatelessWidget {
  final bool isDarkMode;

  const StoreManagementScreen({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🏪 店铺管理', style: theme.textTheme.headlineLarge),
          const SizedBox(height: AppTheme.spacingMedium),
          Text('管理所有拼多多店铺，快速切换和查看数据', style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppTheme.spacingLarge),

          // 添加店铺按钮
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('添加店铺'),
          ),
          const SizedBox(height: AppTheme.spacingLarge),

          // 店铺列表
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppTheme.spacingLarge,
            crossAxisSpacing: AppTheme.spacingLarge,
            children: [
              StoreCard(
                name: '时尚女装店',
                category: '女装',
                todaySales: 5680,
                orders: 89,
                status: 'active',
              ),
              StoreCard(
                name: '运动鞋服专营',
                category: '运动',
                todaySales: 3240,
                orders: 45,
                status: 'active',
              ),
              StoreCard(
                name: '家居生活馆',
                category: '家居',
                todaySales: 1890,
                orders: 22,
                status: 'inactive',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ================ 汇总分析页面 ================
class SummaryScreen extends StatelessWidget {
  final ThemeColor themeColor;
  final bool isDarkMode;

  const SummaryScreen({
    super.key,
    required this.themeColor,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📈 汇总分析', style: theme.textTheme.headlineLarge),
          const SizedBox(height: AppTheme.spacingMedium),
          Text('多店铺数据聚合，全局视角分析经营状况', style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppTheme.spacingLarge),

          // 时间范围选择
          Row(
            children: [
              FilledButton(onPressed: () {}, child: const Text('今日')),
              const SizedBox(width: AppTheme.spacingSmall),
              OutlinedButton(onPressed: () {}, child: const Text('本周')),
              const SizedBox(width: AppTheme.spacingSmall),
              OutlinedButton(onPressed: () {}, child: const Text('本月')),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.download),
                label: const Text('导出Excel'),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLarge),

          // 财务指标
          Text('财务指标', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppTheme.spacingMedium),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppTheme.spacingLarge,
            crossAxisSpacing: AppTheme.spacingLarge,
            childAspectRatio: 2.0,
            children: [
              MetricCard(
                icon: Icons.account_balance_wallet,
                title: '总销售额',
                value: '¥128,580',
                color: AppTheme.successColor,
                changePercent: 12.5,
              ),
              MetricCard(
                icon: Icons.payments,
                title: '总利润',
                value: '¥32,450',
                color: const Color(0xFF8B5CF6),
                changePercent: 8.3,
              ),
              MetricCard(
                icon: Icons.receipt_long,
                title: '总成本',
                value: '¥96,130',
                color: AppTheme.warningColor,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLarge),

          // 订单指标
          Text('订单指标', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppTheme.spacingMedium),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppTheme.spacingLarge,
            crossAxisSpacing: AppTheme.spacingLarge,
            childAspectRatio: 2.0,
            children: [
              MetricCard(icon: Icons.receipt_long, title: '总订单', value: '1,256', color: const Color(0xFF2563EB)),
              MetricCard(icon: Icons.check_circle, title: '已完成', value: '985', color: AppTheme.successColor),
              MetricCard(icon: Icons.pending, title: '待发货', value: '198', color: AppTheme.warningColor),
              MetricCard(icon: Icons.warning, title: '异常订单', value: '73', color: AppTheme.errorColor),
            ],
          ),
        ],
      ),
    );
  }
}

// ================ 供应商CRM页面 ================
class SupplierScreen extends StatelessWidget {
  final bool isDarkMode;

  const SupplierScreen({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🏭 供应商CRM', style: theme.textTheme.headlineLarge),
          const SizedBox(height: AppTheme.spacingMedium),
          Text('管理供应商信息，评分和预警系统', style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppTheme.spacingLarge),

          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('添加供应商'),
          ),
          const SizedBox(height: AppTheme.spacingLarge),

          // 供应商列表
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            itemBuilder: (context, index) {
              return Card(
                margin: const EdgeInsets.only(bottom: AppTheme.spacingMedium),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text('供应商${index + 1}'),
                  subtitle: Text('主营类目：${['服装', '鞋类', '箱包', '配饰', '家居'][index]}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildScoreIndicator(4.5 + index * 0.1),
                      const SizedBox(width: AppTheme.spacingMedium),
                      FilledButton(
                        onPressed: () {},
                        child: const Text('查看详情'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScoreIndicator(double score) {
    Color color;
    if (score >= 4.5) {
      color = AppTheme.successColor;
    } else if (score >= 4.0) {
      color = AppTheme.warningColor;
    } else {
      color = AppTheme.errorColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${score.toStringAsFixed(1)}分',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// ================ 订单管理页面 ================
class OrderScreen extends StatelessWidget {
  final bool isDarkMode;

  const OrderScreen({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('📦 订单管理', style: theme.textTheme.headlineLarge),
          const SizedBox(height: AppTheme.spacingMedium),
          Text('多店铺订单统一管理和跟踪', style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppTheme.spacingLarge),

          // 筛选器
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.filter_list),
                label: const Text('全部状态'),
              ),
              const SizedBox(width: AppTheme.spacingSmall),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.store),
                label: const Text('全部店铺'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.refresh),
                label: const Text('刷新数据'),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLarge),

          // 订单统计卡片
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppTheme.spacingLarge,
            crossAxisSpacing: AppTheme.spacingLarge,
            childAspectRatio: 2.0,
            children: [
              MetricCard(icon: Icons.receipt_long, title: '总订单', value: '1,256', color: const Color(0xFF2563EB)),
              MetricCard(icon: Icons.pending, title: '待处理', value: '89', color: AppTheme.warningColor),
              MetricCard(icon: Icons.local_shipping, title: '运输中', value: '156', color: const Color(0xFF8B5CF6)),
              MetricCard(icon: Icons.warning, title: '异常', value: '12', color: AppTheme.errorColor),
            ],
          ),
          const SizedBox(height: AppTheme.spacingLarge),

          // 订单列表占位
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingLarge),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.receipt_long, size: 64, color: theme.colorScheme.primary),
                    const SizedBox(height: AppTheme.spacingMedium),
                    Text('订单列表将在后续版本完善', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================ 数据卡片组件 ================
class MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final double? changePercent;

  const MetricCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    this.changePercent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMedium),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              if (changePercent != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: changePercent! > 0
                        ? AppTheme.successColor.withOpacity(0.1)
                        : AppTheme.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${changePercent! > 0 ? '↑' : '↓'} ${changePercent!.abs().toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: changePercent! > 0 ? AppTheme.successColor : AppTheme.errorColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ================ 店铺卡片组件 ================
class StoreCard extends StatelessWidget {
  final String name;
  final String category;
  final double todaySales;
  final int orders;
  final String status;

  const StoreCard({
    super.key,
    required this.name,
    required this.category,
    required this.todaySales,
    required this.orders,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = status == 'active';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: isActive ? AppTheme.successColor : Colors.grey,
                  child: Icon(Icons.store, color: Colors.white),
                ),
                const SizedBox(width: AppTheme.spacingMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.bodyLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        category,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive ? AppTheme.successColor.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isActive ? '运营中' : '已暂停',
                    style: TextStyle(
                      color: isActive ? AppTheme.successColor : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            const Divider(),
            const SizedBox(height: AppTheme.spacingSmall),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('今日销售', style: theme.textTheme.bodyMedium),
                    Text(
                      '¥${NumberFormat('#,###').format(todaySales)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('订单数', style: theme.textTheme.bodyMedium),
                    Text(
                      '$orders',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMedium),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {},
                child: const Text('查看详情'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
