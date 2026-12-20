/// The labels intentionally match the legacy Daybook payment modes.
enum PosPaymentMode {
  cash('Cash'),
  upi('UPI'),
  card('Card'),
  bankTransfer('Bank Transfer'),
  credit('Credit'),
  others('Others');

  const PosPaymentMode(this.daybookLabel);
  final String daybookLabel;

  static PosPaymentMode fromDaybookLabel(String label) =>
      PosPaymentMode.values.firstWhere((mode) => mode.daybookLabel == label);
}

class PosPayment {
  const PosPayment({required this.mode, required this.amount});
  final PosPaymentMode mode;
  final double amount;

  Map<String, dynamic> toJson() => {
    'mode': mode.name, 'amount': amount,
  };

  factory PosPayment.fromJson(Map<String, dynamic> json) => PosPayment(
    mode: PosPaymentMode.values.byName(json['mode'] as String),
    amount: (json['amount'] as num).toDouble(),
  );
}

class PosDaybookSyncRecord {
  const PosDaybookSyncRecord({
    required this.posBillId,
    required this.daybookBillNumber,
    required this.orderId,
    required this.amount,
    required this.payments,
    required this.billDate,
    this.isSettled = true,
    this.isCancelled = false,
    this.cancellationReason = '',
  });

  final String posBillId;
  final String daybookBillNumber;
  final String orderId;
  final double amount;
  final List<PosPayment> payments;
  final DateTime billDate;
  final bool isSettled;
  final bool isCancelled;
  final String cancellationReason;

  Map<String, dynamic> toJson() => {
    'posBillId': posBillId, 'daybookBillNumber': daybookBillNumber,
    'orderId': orderId, 'amount': amount,
    'payments': payments.map((e) => e.toJson()).toList(),
    'billDate': billDate.toIso8601String(), 'isSettled': isSettled,
    'isCancelled': isCancelled, 'cancellationReason': cancellationReason,
  };

  factory PosDaybookSyncRecord.fromJson(Map<String, dynamic> json) =>
      PosDaybookSyncRecord(
    posBillId: json['posBillId'] as String,
    daybookBillNumber: json['daybookBillNumber'] as String,
    orderId: json['orderId'] as String,
    amount: (json['amount'] as num).toDouble(),
    payments: (json['payments'] as List<dynamic>)
      .map((e) => PosPayment.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList(),
    billDate: DateTime.parse(json['billDate'] as String),
    isSettled: json['isSettled'] as bool? ?? true,
    isCancelled: json['isCancelled'] as bool? ?? false,
    cancellationReason: json['cancellationReason'] as String? ?? '',
  );
}
