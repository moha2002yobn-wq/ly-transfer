class AppUser {
  final String id;
  final String name;
  final String username;
  final double balance;
  final String accountNumber;
  const AppUser({
    required this.name,
    required this.id,
    required this.accountNumber,
    required this.balance,
    required this.username,
  });
  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      name: json['name'] as String,
      id: json['id'] as String,
      accountNumber: json['accountNumber'] as String,
      balance: (json['balance'] as num).toDouble(),
      username: json['username'] as String,
    );
  } //factory
  AppUser copyWith({double? balance}) {
    return AppUser(
      name: name,
      id: id,
      accountNumber: accountNumber,
      balance: balance ?? this.balance,
      username: username,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'accountNumber': accountNumber,
      'balance': balance,
      'username': username,
    };
  }
} //class
