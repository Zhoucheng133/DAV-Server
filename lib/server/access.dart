import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Account {
  const Account(
      {required this.name, this.password = '', this.readOnly = false});

  final String name;
  final String password;
  final bool readOnly;

  static bool validName(String name) =>
      name.trim().isNotEmpty && !name.contains(':');

  Map<String, Object> get settings => {'name': name, 'readonly': readOnly};
}

class Access {
  const Access({
    this.anonymous = true,
    this.anonymousReadOnly = false,
    this.users = const [],
  });

  final bool anonymous;
  final bool anonymousReadOnly;
  final List<Account> users;

  factory Access.load(SharedPreferences prefs) {
    final saved = prefs.getString('access');
    if (saved != null) {
      final data = jsonDecode(saved) as Map<String, dynamic>;
      return Access(
        anonymous: data['anonymous'] as bool,
        anonymousReadOnly: data['anonymousReadOnly'] as bool,
        users: [
          for (final user in data['users'] as List)
            Account(
                name: user['name'] as String,
                readOnly: user['readonly'] as bool),
        ],
      );
    }

    // Migrate the previous single account without changing its permissions.
    final name = prefs.getString('username') ?? '';
    final anonymous = prefs.getBool('anonymous') ?? name.isEmpty;
    final readOnly = prefs.getBool('readOnly') ?? false;
    return Access(
      anonymous: anonymous,
      anonymousReadOnly: anonymous && readOnly,
      users: [
        if (name.isNotEmpty)
          Account(
              name: name,
              password: prefs.getString('password') ?? '',
              readOnly: readOnly),
      ],
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    // Store names and permissions together. Passwords stay in this session.
    final saved = await prefs.setString(
        'access',
        jsonEncode({
          'anonymous': anonymous,
          'anonymousReadOnly': anonymousReadOnly,
          'users': users.map((user) => user.settings).toList(),
        }));
    if (saved) {
      for (final key in ['username', 'password', 'anonymous', 'readOnly']) {
        if (prefs.containsKey(key)) await prefs.remove(key);
      }
    }
  }

  bool get valid {
    if (anonymous) return true;
    final names = <String>{};
    return users.isNotEmpty &&
        users.every((user) =>
            Account.validName(user.name) &&
            user.password.isNotEmpty &&
            names.add(user.name));
  }

  String get usersJson {
    if (anonymous) return '[]';
    if (!valid) throw StateError('Missing, invalid or duplicate account');
    return jsonEncode([
      for (final user in users) {...user.settings, 'password': user.password},
    ]);
  }
}
