class CaseModel {
  final int? id;
  final String caseNumber;
  final String caseYear;
  final String plaintiff;
  final String defendant;
  final DateTime hearingDate;
  final String decision;
  final String decisionParty; // 'نحن' | 'الطرف الآخر' | 'المحكمة'
  final DateTime? nextHearingDate;
  final String courtName;
  final double totalFees;
  final String feesArrangement;
  final double paidAmount;
  final bool decisionExecuted;
  final String executionNotes;

  CaseModel({
    this.id,
    required this.caseNumber,
    required this.caseYear,
    required this.plaintiff,
    required this.defendant,
    required this.hearingDate,
    required this.decision,
    required this.decisionParty,
    this.nextHearingDate,
    required this.courtName,
    this.totalFees = 0.0,
    this.feesArrangement = '',
    this.paidAmount = 0.0,
    this.decisionExecuted = false,
    this.executionNotes = '',
  });

  double get remainingAmount => (totalFees - paidAmount).clamp(0, double.infinity);

  bool get isConcernedUs => decisionParty == 'نحن';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'caseNumber': caseNumber,
      'caseYear': caseYear,
      'plaintiff': plaintiff,
      'defendant': defendant,
      'hearingDate': hearingDate.toIso8601String(),
      'decision': decision,
      'decisionParty': decisionParty,
      'nextHearingDate': nextHearingDate?.toIso8601String(),
      'courtName': courtName,
      'totalFees': totalFees,
      'feesArrangement': feesArrangement,
      'paidAmount': paidAmount,
      'decisionExecuted': decisionExecuted ? 1 : 0,
      'executionNotes': executionNotes,
    };
  }

  factory CaseModel.fromMap(Map<String, dynamic> map) {
    return CaseModel(
      id: map['id'] as int?,
      caseNumber: map['caseNumber'] ?? '',
      caseYear: map['caseYear'] ?? '',
      plaintiff: map['plaintiff'] ?? '',
      defendant: map['defendant'] ?? '',
      hearingDate: DateTime.tryParse(map['hearingDate'] ?? '') ?? DateTime.now(),
      decision: map['decision'] ?? '',
      decisionParty: map['decisionParty'] ?? 'المحكمة',
      nextHearingDate: map['nextHearingDate'] != null && map['nextHearingDate'].toString().isNotEmpty
          ? DateTime.tryParse(map['nextHearingDate'])
          : null,
      courtName: map['courtName'] ?? '',
      totalFees: (map['totalFees'] as num?)?.toDouble() ?? 0.0,
      feesArrangement: map['feesArrangement'] ?? '',
      paidAmount: (map['paidAmount'] as num?)?.toDouble() ?? 0.0,
      decisionExecuted: (map['decisionExecuted'] ?? 0) == 1,
      executionNotes: map['executionNotes'] ?? '',
    );
  }

  CaseModel copyWith({
    int? id,
    String? caseNumber,
    String? caseYear,
    String? plaintiff,
    String? defendant,
    DateTime? hearingDate,
    String? decision,
    String? decisionParty,
    DateTime? nextHearingDate,
    String? courtName,
    double? totalFees,
    String? feesArrangement,
    double? paidAmount,
    bool? decisionExecuted,
    String? executionNotes,
  }) {
    return CaseModel(
      id: id ?? this.id,
      caseNumber: caseNumber ?? this.caseNumber,
      caseYear: caseYear ?? this.caseYear,
      plaintiff: plaintiff ?? this.plaintiff,
      defendant: defendant ?? this.defendant,
      hearingDate: hearingDate ?? this.hearingDate,
      decision: decision ?? this.decision,
      decisionParty: decisionParty ?? this.decisionParty,
      nextHearingDate: nextHearingDate ?? this.nextHearingDate,
      courtName: courtName ?? this.courtName,
      totalFees: totalFees ?? this.totalFees,
      feesArrangement: feesArrangement ?? this.feesArrangement,
      paidAmount: paidAmount ?? this.paidAmount,
      decisionExecuted: decisionExecuted ?? this.decisionExecuted,
      executionNotes: executionNotes ?? this.executionNotes,
    );
  }
}
