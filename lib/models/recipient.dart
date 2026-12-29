enum RecipientType { person, company }

class Recipient {
  final String name;
  final String iban;
  final RecipientType type;
  const Recipient({required this.name, required this.iban, required this.type});
  factory Recipient.fromJson(Map<String, dynamic> json) {
    return Recipient(
      name: json['name'] as String,
      iban: json['iban'] as String,
      type: RecipientType.values.byName(json['type'] as String),
    );
  } //factory
  Map<String, dynamic> toJson() {
    return {'name': name, 'type': type.name, 'iban': iban};
  }
} //class
