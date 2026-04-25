class DefaultInterest {
  final bool enabled;
  final double value;

  const DefaultInterest({this.enabled = false, this.value = 5.0});

  DefaultInterest copyWith({bool? enabled, double? value}) {
    return DefaultInterest(enabled: enabled ?? this.enabled, value: value ?? this.value);
  }
}

class AppSettings {
  final DefaultInterest defaultInterest;

  const AppSettings({this.defaultInterest = const DefaultInterest()});

  AppSettings copyWith({DefaultInterest? defaultInterest}) {
    return AppSettings(defaultInterest: defaultInterest ?? this.defaultInterest);
  }
}

class AppUser {
  final String username;
  final String email;

  const AppUser({required this.username, required this.email});

  AppUser copyWith({String? username, String? email}) {
    return AppUser(username: username ?? this.username, email: email ?? this.email);
  }
}
