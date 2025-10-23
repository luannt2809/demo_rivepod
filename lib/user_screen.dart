import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

class User {
  final int id;
  final String name;

  User({required this.id, required this.name});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(id: json['id'], name: json['name']);
  }
}

Future<List<User>> fetchUserData() async {
  print('>>> Bắt đầu gọi API...'); // Log 1
  final response = await http.get(
    Uri.parse('https://jsonplaceholder.typicode.com/users'),
  );
  print(response.request);
  print('Status: ${response.statusCode} - ${response.reasonPhrase}');
  if (response.statusCode == 200) {
    return List<User>.from(
      json.decode(response.body).map((x) => User.fromJson(x)),
    );
  } else {
    throw Exception(
      'Lỗi API: ${response.statusCode} - ${response.reasonPhrase}',
    );
  }
}

final userProvider = FutureProvider<List<User>>((_) {
  return fetchUserData();
});

class AsyncUserNotifier extends AsyncNotifier<List<User>> {
  @override
  FutureOr<List<User>> build() async {
    return await fetchUserData();
  }
}

final asyncUserProvider = AsyncNotifierProvider<AsyncUserNotifier, List<User>>(
  AsyncUserNotifier.new,
);

class UserScreen extends ConsumerWidget {
  const UserScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<User>> userAsyncValue = ref.watch(userProvider);
    final AsyncValue<List<User>> userAsyncValueNew = ref.watch(
      asyncUserProvider,
    );

    return Scaffold(
      appBar: AppBar(title: Text("Riverpod FutureProvider Example")),
      body: userAsyncValueNew.when(
        error: (err, stack) => ListTile(title: Text('Lỗi: $err')),
        loading: () => Center(child: const CircularProgressIndicator()),
        data: (data) {
          return ListView.builder(
            itemBuilder: (context, index) {
              final user = data[index];
              return ListTile(title: Text(user.name));
            },
            itemCount: data.length,
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.invalidate(userProvider);
        },
        child: Icon(Icons.refresh),
      ),
    );
  }
}
