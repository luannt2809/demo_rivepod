import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

/// ## Giải thích chi tiết Lớp `Todo`
///
/// Lớp `Todo` là một lớp mô hình dữ liệu (data model) đơn giản, bất biến (immutable).
/// "Bất biến" có nghĩa là một khi một đối tượng `Todo` được tạo ra, các thuộc tính của nó (`id`, `description`, `completed`) không thể thay đổi trực tiếp.
/// Điều này rất quan trọng trong Riverpod và quản lý state nói chung, vì nó giúp ngăn ngừa các lỗi không mong muốn và làm cho việc theo dõi các thay đổi trạng thái trở nên dễ dàng hơn.

class Todo {
  final String id;
  final String description;
  final bool completed;

  /// ### Constructor (Hàm khởi tạo)
  /// - `id` và `description` là các tham số bắt buộc (`required`), nghĩa là bạn phải cung cấp chúng khi tạo một đối tượng `Todo` mới.
  /// - `completed` là một tham số tùy chọn với giá trị mặc định là `false`. Nếu bạn không cung cấp giá trị cho `completed`, nó sẽ tự động được đặt thành `false`.
  Todo({this.completed = false, required this.description, required this.id});

  /// ### Phương thức `copyWith`
  /// - Vì lớp `Todo` là bất biến, bạn không thể thay đổi trực tiếp các thuộc tính của nó.
  /// - Phương thức `copyWith` cho phép bạn tạo một *bản sao* mới của đối tượng `Todo` hiện tại, nhưng với một vài thuộc tính đã được cập nhật.
  /// - Ví dụ: `todo.copyWith(completed: true)` sẽ tạo một đối tượng `Todo` hoàn toàn mới có cùng `id` và `description` nhưng có `completed` là `true`.
  /// - Toán tử `??` (null-aware operator) được sử dụng để giữ lại giá trị cũ nếu không có giá trị mới nào được cung cấp.
  Todo copyWith({String? id, String? description, bool? completed}) {
    return Todo(
      id: id ?? this.id,
      description: description ?? this.description,
      completed: completed ?? this.completed,
    );
  }

  /// ### Ghi đè toán tử `==` và `hashCode`
  /// - Mặc định, trong Dart, hai đối tượng chỉ được coi là bằng nhau (`==`) nếu chúng là cùng một thực thể trong bộ nhớ (`identical`).
  /// - Việc ghi đè `operator ==` cho phép bạn định nghĩa lại khái niệm "bằng nhau". Ở đây, hai đối tượng `Todo` được coi là bằng nhau nếu tất cả các thuộc tính (`id`, `description`, `completed`) của chúng giống hệt nhau.
  /// - Khi bạn ghi đè `operator ==`, bạn cũng *phải* ghi đè `hashCode`. `hashCode` trả về một số nguyên đại diện cho trạng thái của đối tượng. Các đối tượng bằng nhau phải có `hashCode` giống nhau.
  /// - Điều này rất quan trọng để các cấu trúc dữ liệu như `Set` và `Map` hoạt động chính xác.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Todo &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          description == other.description &&
          completed == other.completed;

  @override
  int get hashCode => id.hashCode ^ description.hashCode ^ completed.hashCode;
}

/// ## Giải thích chi tiết Lớp `TodoNotifier`
///
/// `TodoNotifier` là một lớp quản lý trạng thái (state management class) kế thừa từ `StateNotifier<List<Todo>>`.
/// - `StateNotifier` là một class đặc biệt từ package Riverpod được thiết kế để quản lý một trạng thái (state) duy nhất.
/// - `<List<Todo>>` chỉ định rằng trạng thái mà `TodoNotifier` quản lý là một danh sách các đối tượng `Todo`.
/// - Trạng thái này được lưu trữ trong một thuộc tính có tên là `state`. Bạn không thể sửa đổi trực tiếp `state` (ví dụ: `state.add(...)`), mà phải tạo một danh sách mới và gán lại cho `state`.
///   Điều này đảm bảo rằng các widget đang "lắng nghe" sự thay đổi sẽ được thông báo và xây dựng lại giao diện.

class TodoNotifier extends StateNotifier<List<Todo>> {
  /// ### Constructor (Hàm khởi tạo)
  /// - `super([])` gọi hàm khởi tạo của `StateNotifier` và cung cấp giá trị ban đầu cho trạng thái là một danh sách rỗng (`[]`).
  TodoNotifier() : super([]);

  /// ### Phương thức `addTodo`
  /// - Phương thức này nhận vào một `description` (chuỗi mô tả công việc).
  /// - Nó tạo ra một danh sách `Todo` mới bằng cách:
  ///   1. `...state`: Sử dụng "spread operator" để sao chép tất cả các `Todo` hiện có từ danh sách `state` cũ.
  ///   2. `Todo(...)`: Tạo một đối tượng `Todo` mới với `description` được cung cấp và một `id` duy nhất được tạo từ thời gian hiện tại.
  /// - Sau đó, nó gán danh sách hoàn toàn mới này cho `state`, kích hoạt việc xây dựng lại UI.
  void addTodo(String description) {
    state = [
      ...state,
      Todo(
        description: description,
        id: DateTime.now().microsecondsSinceEpoch.toString(),
      ),
    ];
  }

  /// ### Phương thức `toggleTodo`
  /// - Phương thức này nhận vào `id` của `Todo` cần thay đổi trạng thái hoàn thành.
  /// - Nó tạo một danh sách mới bằng cách duyệt qua danh sách `state` cũ (`for (final todo in state)`).
  /// - Đối với mỗi `todo` trong danh sách:
  ///   - Nếu `todo.id` khớp với `id` được cung cấp, nó tạo một bản sao của `todo` đó bằng `copyWith`, đảo ngược giá trị `completed` (`!todo.completed`).
  ///   - Nếu không, nó giữ nguyên `todo` đó.
  /// - Danh sách mới kết quả được gán cho `state`.
  void toggleTodo(String id) {
    state = [
      for (final todo in state)
        if (todo.id == id) todo.copyWith(completed: !todo.completed) else todo,
    ];
  }

  /// ### Phương thức `removeTodo`
  /// - Phương thức này nhận vào `id` của `Todo` cần xóa.
  /// - Nó sử dụng phương thức `where` của `List` để lọc và tạo ra một danh sách mới chỉ chứa những `todo` có `id` *không* khớp với `id` được cung cấp.
  /// - `.toList()` chuyển kết quả từ `Iterable` (được trả về bởi `where`) thành một `List`.
  /// - Danh sách mới này sau đó được gán cho `state`.
  void removeTodo(String id) {
    state = state.where((todo) => todo.id != id).toList();
  }
}

class TodoNotifierNew extends Notifier<List<Todo>> {
  @override
  List<Todo> build() {
    return [];
  }

  void addTodo(String description) {
    state = [
      ...state,
      Todo(
        description: description,
        id: DateTime.now().microsecondsSinceEpoch.toString(),
      ),
    ];
  }

  void toggleTodo(String id) {
    state = [
      for (final todo in state)
        if (todo.id == id) todo.copyWith(completed: !todo.completed) else todo,
    ];
  }

  void removeTodo(String id) {
    state = state.where((todo) => todo.id != id).toList();
  }
}

class TodoScreen extends ConsumerWidget {
  TodoScreen({super.key});

  final todoProvider = StateNotifierProvider<TodoNotifier, List<Todo>>(
    (ref) => TodoNotifier(),
  );

  final todoProviderNew = NotifierProvider<TodoNotifierNew, List<Todo>>(
    TodoNotifierNew.new,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Todo> todos = ref.watch(todoProviderNew);
    return Scaffold(
      appBar: AppBar(title: Text("Riverpod Todo List")),
      body: ListView.builder(
        itemBuilder: (context, index) {
          final todo = todos[index];
          return ListTile(
            title: Text(
              todo.description,
              style: TextStyle(
                decoration: todo.completed ? TextDecoration.lineThrough : null,
              ),
            ),
            leading: Checkbox(
              value: todo.completed,
              onChanged: (value) {
                ref.read(todoProviderNew.notifier).toggleTodo(todo.id);
              },
            ),
            trailing: IconButton(
              onPressed: () {
                ref.read(todoProviderNew.notifier).removeTodo(todo.id);
              },
              icon: Icon(Icons.delete),
            ),
          );
        },
        itemCount: todos.length,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref
              .read(todoProviderNew.notifier)
              .addTodo("Todo ${todos.length + 1}");
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
