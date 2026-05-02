import 'package:cloud_firestore/cloud_firestore.dart';

/// Platform commission rate applied to every completed job.
const double kCommissionRate = 0.15;
const double kProviderRate = 1.0 - kCommissionRate; // 0.85

class DailyEarning {
  final DateTime date;
  final double amount;
  final int jobsCount;

  const DailyEarning({
    required this.date,
    required this.amount,
    required this.jobsCount,
  });
}

class Transaction {
  final String id;
  final String requestId;
  final double amount;
  final double commission;
  final double netAmount;
  final DateTime date;
  final String description;

  const Transaction({
    required this.id,
    required this.requestId,
    required this.amount,
    required this.commission,
    required this.netAmount,
    required this.date,
    required this.description,
  });

  factory Transaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Transaction(
      id: doc.id,
      requestId: data['requestId'] as String? ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0,
      commission: (data['commission'] as num?)?.toDouble() ?? 0,
      netAmount: (data['netAmount'] as num?)?.toDouble() ?? 0,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      description: data['description'] as String? ?? '',
    );
  }
}

class EarningsData {
  final double todayEarnings;
  final double monthEarnings;
  final double totalEarnings;
  final double pendingBalance;
  final List<DailyEarning> weeklyEarnings;
  final List<Transaction> recentTransactions;
  final double commissionRate;

  const EarningsData({
    required this.todayEarnings,
    required this.monthEarnings,
    required this.totalEarnings,
    required this.pendingBalance,
    required this.weeklyEarnings,
    required this.recentTransactions,
    this.commissionRate = 0.15,
  });
}
