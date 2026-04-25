enum InstallmentStatus { paid, pending, overdue }

class Installment {
  final int id;
  final DateTime dueDate;
  final double amount;
  final InstallmentStatus status;

  const Installment({
    required this.id,
    required this.dueDate,
    required this.amount,
    required this.status,
  });

  Installment copyWith({InstallmentStatus? status}) {
    return Installment(
      id: id,
      dueDate: dueDate,
      amount: amount,
      status: status ?? this.status,
    );
  }

  InstallmentStatus get nextStatus {
    switch (status) {
      case InstallmentStatus.pending:
        return InstallmentStatus.paid;
      case InstallmentStatus.paid:
        return InstallmentStatus.overdue;
      case InstallmentStatus.overdue:
        return InstallmentStatus.pending;
    }
  }

  String get statusLabel {
    switch (status) {
      case InstallmentStatus.paid:
        return 'Pagada';
      case InstallmentStatus.pending:
        return 'Pendiente';
      case InstallmentStatus.overdue:
        return 'Atrasada';
    }
  }
}
