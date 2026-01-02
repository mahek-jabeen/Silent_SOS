class Contact {
  final String id;
  final String name;
  final String phoneNumber;
  final ContactType type;
  final bool isEnabled;
  bool isPrimary;
  final String relation;

  Contact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.type,
    this.isEnabled = true,
    this.isPrimary = false,
    this.relation = 'Contact',
  });

  Contact copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    ContactType? type,
    bool? isEnabled,
    bool? isPrimary,
    String? relation,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      type: type ?? this.type,
      isEnabled: isEnabled ?? this.isEnabled,
      isPrimary: isPrimary ?? this.isPrimary,
      relation: relation ?? this.relation,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'type': type.toString(),
      'isEnabled': isEnabled,
      'isPrimary': isPrimary,
      'relation': relation,
    };
  }

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String,
      type: ContactType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => ContactType.sms,
      ),
      isEnabled: json['isEnabled'] as bool? ?? true,
      isPrimary: json['isPrimary'] as bool? ?? false,
      relation: json['relation'] as String? ?? 'Contact',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Contact &&
        other.id == id &&
        other.name == name &&
        other.phoneNumber == phoneNumber &&
        other.type == type &&
        other.isEnabled == isEnabled &&
        other.isPrimary == isPrimary &&
        other.relation == relation;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        phoneNumber.hashCode ^
        type.hashCode ^
        isEnabled.hashCode ^
        isPrimary.hashCode ^
        relation.hashCode;
  }

  @override
  String toString() {
    return 'Contact(id: $id, name: $name, phoneNumber: $phoneNumber, type: $type, isEnabled: $isEnabled, isPrimary: $isPrimary, relation: $relation)';
  }
}

enum ContactType {
  sms,
  whatsapp,
  call,
}
