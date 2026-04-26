class RespondentIdentity {
  final String fullName;

  const RespondentIdentity({
    required this.fullName,
  });

  String get trimmedFullName => fullName.trim();

  bool get hasName => trimmedFullName.isNotEmpty;

  String get safeFileName {
    final normalized = trimmedFullName.replaceAll(RegExp(r'\s+'), '_');
    return normalized.replaceAll(RegExp(r'[^\w\-]'), '');
  }

  Map<String, dynamic> toMap() {
    return {
      'full_name': trimmedFullName,
    };
  }

  factory RespondentIdentity.fromMap(Map<String, dynamic> map) {
    return RespondentIdentity(
      fullName: (map['full_name'] ?? '').toString(),
    );
  }

  RespondentIdentity copyWith({
    String? fullName,
  }) {
    return RespondentIdentity(
      fullName: fullName ?? this.fullName,
    );
  }

  @override
  String toString() {
    return 'RespondentIdentity(fullName: $fullName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is RespondentIdentity &&
        other.fullName == fullName;
  }

  @override
  int get hashCode => fullName.hashCode;
}