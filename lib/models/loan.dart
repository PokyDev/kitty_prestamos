import 'installment.dart';
import 'borrower.dart';

enum InstallmentType { monthly, weekly }

enum LoanStatus { active, warning, critical, completed }

class Loan {
  final String id;
  final Borrower borrower;
  final double amount;
  final double interestRate;
  final InstallmentType installmentType;
  final int totalInstallments;
  final DateTime startDate;
  final List<Installment> installments;

  const Loan({
    required this.id,
    required this.borrower,
    required this.amount,
    required this.interestRate,
    required this.installmentType,
    required this.totalInstallments,
    required this.startDate,
    required this.installments,
  });

  Loan copyWith({List<Installment>? installments}) {
    return Loan(
      id: id,
      borrower: borrower,
      amount: amount,
      interestRate: interestRate,
      installmentType: installmentType,
      totalInstallments: totalInstallments,
      startDate: startDate,
      installments: installments ?? this.installments,
    );
  }

  LoanStatus get status {
    final overdue = installments.where((i) => i.status == InstallmentStatus.overdue).length;
    final paid = installments.where((i) => i.status == InstallmentStatus.paid).length;
    if (paid == totalInstallments) return LoanStatus.completed;
    if (overdue >= 3) return LoanStatus.critical;
    if (overdue >= 1) return LoanStatus.warning;
    return LoanStatus.active;
  }

  int get paidCount => installments.where((i) => i.status == InstallmentStatus.paid).length;
  int get overdueCount => installments.where((i) => i.status == InstallmentStatus.overdue).length;

  double get totalToReceive => installments.fold(0, (s, i) => s + i.amount);
  double get profit => totalToReceive - amount;
  double get remaining => installments.where((i) => i.status != InstallmentStatus.paid).fold(0, (s, i) => s + i.amount);
  double get interestPerInstallment => amount * interestRate / 100;

  String get statusLabel {
    switch (status) {
      case LoanStatus.completed:
        return 'Pagado';
      case LoanStatus.critical:
        return 'Crítico';
      case LoanStatus.warning:
        return 'Atrasado';
      case LoanStatus.active:
        return 'Al día';
    }
  }

  String get typeLabel => installmentType == InstallmentType.monthly ? 'mensual' : 'semanal';
}
