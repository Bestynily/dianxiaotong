# Dart 3.11.4 技术文档

## 版本特性概述

Dart 3.11.4 是Flutter 3.41.6的开发语言版本，提供了强大的类型安全和现代编程特性。

### 核心特性
- **空值安全（Sound Null Safety）**：编译时防止空引用异常
- **模式匹配（Pattern Matching）**：强大的switch表达式和解构功能
- **记录类型（Records）**：轻量级多值聚合类型
- **密封类（Sealed Classes）**：类型安全的类层次结构
- **类修饰符（Class Modifiers）**：fine-grained控制类的使用方式

## 已知问题

### 语言限制
- Isolate间通信需要序列化数据
- 泛型类型在运行时可能被擦除
- 某些反射功能在AOT编译时不可用

### 性能考虑
- 频繁的对象创建可能影响GC性能
- 深度递归可能导致栈溢出
- 大型正则表达式编译可能耗时

## 最佳实践

### 空值安全
```dart
// 推荐：明确声明可空类型
String? nullableName;
String nonNullableName = 'default';

// 推荐：使用空值感知操作符
print(user?.name ?? 'Unknown');
user?.address?.street;

// 推荐：使用late延迟初始化
late TextEditingController controller;

@override
void initState() {
  super.initState();
  controller = TextEditingController();
}

@override
void dispose() {
  controller.dispose();
  super.dispose();
}
```

### 模式匹配
```dart
// 记录解构
var (name, age) = getUserInfo();
print('$name is $age years old');

// 命名记录字段
var (:name, :age) = getUserInfoNamed();

// Switch表达式
String describeValue(Object value) => switch (value) {
  int i => 'Integer: $i',
  String s => 'String: $s',
  null => 'Null value',
  _ => 'Unknown type',
};

// 守卫子句
String classify(int n) => switch (n) {
  < 0 => 'negative',
  == 0 => 'zero',
  > 0 && < 10 => 'small positive',
  _ => 'large positive',
};
```

### 记录类型
```dart
// 返回多个值
(String, int) getUserInfo() {
  return ('Alice', 30);
}

// 使用命名字段
({String name, int age}) getUserNamed() {
  return (name: 'Bob', age: 25);
}

// 解构赋值
var (name, age) = getUserInfo();
var (:name, :age) = getUserNamed();
```

### 密封类
```dart
// 定义密封类层次结构
sealed class Shape {
  double calculateArea();
}

class Circle implements Shape {
  final double radius;
  Circle(this.radius);
  
  @override
  double calculateArea() => 3.14159 * radius * radius;
}

class Rectangle implements Shape {
  final double width;
  final double height;
  Rectangle(this.width, this.height);
  
  @override
  double calculateArea() => width * height;
}

//  exhaustive switch（编译器检查完整性）
double getArea(Shape shape) => switch (shape) {
  Circle(radius: var r) => 3.14159 * r * r,
  Rectangle(width: var w, height: var h) => w * h,
};
```

### 异步编程
```dart
// async/await
Future<String> fetchData() async {
  final response = await http.get(Uri.parse(url));
  return response.body;
}

// 错误处理
try {
  final data = await fetchData();
  processData(data);
} on SocketException catch (e) {
  print('Network error: $e');
} on FormatException catch (e) {
  print('Data format error: $e');
} catch (e) {
  print('Unexpected error: $e');
}

// 并发执行
Future<void> loadAllData() async {
  final results = await Future.wait([
    fetchUsers(),
    fetchProducts(),
    fetchOrders(),
  ]);
}
```

### Isolate使用
```dart
import 'dart:isolate';

// CPU密集型任务
Future<List<Data>> processLargeDataset(List<RawData> data) async {
  return await compute(expensiveProcessing, data);
}

// 自定义Isolate通信
class DataProcessor {
  late SendPort _sendPort;
  final _receivePort = ReceivePort();
  
  Future<void> initialize() async {
    await Isolate.spawn(
      _isolateEntry,
      _receivePort.sendPort,
    );
    
    _sendPort = await _receivePort.first as SendPort;
  }
  
  static void _isolateEntry(SendPort mainSendPort) {
    final isolateReceivePort = ReceivePort();
    mainSendPort.send(isolateReceivePort.sendPort);
    
    isolateReceivePort.listen((message) {
      // 处理消息
      final result = processMessage(message);
      mainSendPort.send(result);
    });
  }
}
```

## API变化

### Dart 3.x 新特性
- **模式匹配**：增强的switch表达式和if-case
- **记录类型**：原生支持多值返回
- **密封类**：编译器辅助的exhaustiveness检查
- **类修饰符**：`final`、`sealed`、`mixin`、`interface`、`base`

### 废弃特性
- 部分旧的null检查模式已被空值安全取代
- 建议使用新的模式匹配替代复杂的if-else链

## 性能考虑

### 内存管理
```dart
// 及时释放资源
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late StreamSubscription _subscription;
  
  @override
  void initState() {
    super.initState();
    _subscription = stream.listen(handleData);
  }
  
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
```

### 集合优化
```dart
// 使用适当的集合类型
final List<int> fixedList = List.filled(100, 0);
final Set<String> uniqueItems = <String>{};
final Map<String, int> lookup = <String, int>{};

// 避免不必要的对象创建
const constantList = [1, 2, 3];
final cachedResult = computeOnce();
```

### 字符串处理
```dart
// 使用StringBuilder模式
String buildLargeString(List<String> parts) {
  final buffer = StringBuffer();
  for (final part in parts) {
    buffer.write(part);
  }
  return buffer.toString();
}

// 字符串插值优于拼接
String greeting = 'Hello, $name!';
```

## 代码规范

### 命名约定
- 类名：PascalCase（如 `UserService`）
- 变量/函数：camelCase（如 `userName`、`getData()`）
- 常量：lowerCamelCase（如 `maxRetryCount`）
- 文件：snake_case（如 `user_service.dart`）

### 代码组织
```dart
// 推荐的文件结构
import 'dart:async';      // Dart核心库
import 'package:flutter/material.dart';  // 外部包
import 'models/user.dart';  // 内部包

class UserService {
  // 公共API
  Future<User> getUser(String id) async {
    // 实现
  }
  
  // 私有方法
  Future<User> _fetchFromApi(String id) async {
    // 实现
  }
}
```

### 错误处理
```dart
// 自定义异常
class UserNotFoundException implements Exception {
  final String userId;
  UserNotFoundException(this.userId);
  
  @override
  String toString() => 'User not found: $userId';
}

// 抛出和捕获异常
throw UserNotFoundException('user123');

try {
  await getUser('user123');
} on UserNotFoundException catch (e) {
  print(e);
} catch (e, stackTrace) {
  print('Unexpected error: $e');
  print('Stack trace: $stackTrace');
}
```

## 测试

### 单元测试
```dart
import 'package:test/test.dart';

void main() {
  group('UserService', () {
    test('should return user by id', () {
      final service = UserService();
      final user = service.getUser('123');
      expect(user.id, equals('123'));
    });
    
    test('should throw when user not found', () {
      final service = UserService();
      expect(
        () => service.getUser('invalid'),
        throwsA(isA<UserNotFoundException>()),
      );
    });
  });
}
```

### Mocking
```dart
import 'package:mockito/mockito.dart';

class MockUserService extends Mock implements UserService {}

void main() {
  test('should process user data', () {
    final mockService = MockUserService();
    when(mockService.getUser('123')).thenReturn(
      User(id: '123', name: 'Test'),
    );
    
    // 测试逻辑
  });
}
```

## 调试技巧

### 断言
```dart
// 开发时检查前提条件
void processUser(User? user) {
  assert(user != null, 'User cannot be null');
  // 处理逻辑
}

// 自定义断言消息
assert(
  list.isNotEmpty,
  'List must not be empty, got: $list',
);
```

### 日志
```dart
import 'package:logging/logging.dart';

final _log = Logger('UserService');

void initializeLogging() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    print('${record.level.name}: ${record.time}: ${record.message}');
  });
}

void fetchData() {
  _log.info('Starting data fetch');
  try {
    // 逻辑
    _log.info('Data fetched successfully');
  } catch (e) {
    _log.severe('Failed to fetch data', e);
  }
}
```

## 工具链

### 格式化
```bash
# 格式化代码
dart format .

# 检查代码问题
dart analyze

# 修复可自动修复的问题
dart fix --apply
```

### 依赖管理
```bash
# 获取依赖
dart pub get

# 升级依赖
dart pub upgrade

# 检查过期依赖
dart pub outdated

# 验证依赖
dart pub deps
```

## 参考资源
- [Dart官方文档](https://dart.dev/)
- [语言指南](https://dart.dev/guides/language)
- [核心库API](https://api.dart.dev/)
- [包仓库](https://pub.dev/)
- [Effective Dart](https://dart.dev/effective-dart)
