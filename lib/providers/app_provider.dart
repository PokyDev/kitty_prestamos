import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../models/installment.dart';
import '../models/borrower.dart';
import '../models/app_settings.dart';

class AppProvider extends ChangeNotifier {
  bool _isAuthenticated;
  AppUser? _user;
  ThemeMode _themeMode = ThemeMode.light;
  AppSettings _settings = const AppSettings();
  List<Loan> _loans = _buildMockLoans();

  AppProvider({bool skipAuth = false})
      : _isAuthenticated = skipAuth,
        _user = skipAuth ? const AppUser(username: 'Beta', email: 'beta@kittyprestamos.com') : null;

  bool get isAuthenticated => _isAuthenticated;
  AppUser? get user => _user;
  ThemeMode get themeMode => _themeMode;
  AppSettings get settings => _settings;
  List<Loan> get loans => List.unmodifiable(_loans);

  void login(String email) {
    _user = AppUser(username: email.split('@')[0], email: email);
    _isAuthenticated = true;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }

  void updateUser(AppUser user) {
    _user = user;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void updateSettings(AppSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  void addLoan(Loan loan) {
    _loans = [loan, ..._loans];
    notifyListeners();
  }

  void updateLoan(Loan updated) {
    _loans = _loans.map((l) => l.id == updated.id ? updated : l).toList();
    notifyListeners();
  }

  static List<Loan> _buildMockLoans() {
    final now = DateTime.now();
    DateTime ago(int days) => now.subtract(Duration(days: days));
    DateTime moAgo(int m) => DateTime(now.year, now.month - m, now.day);
    DateTime moFwd(int m) => DateTime(now.year, now.month + m, now.day);

    return [
      Loan(
        id: '1',
        borrower: const Borrower(name: 'María García', contact: 'María', email: 'maria@correo.com', phone: '+57 300 123 4567'),
        amount: 500000,
        interestRate: 5,
        installmentType: InstallmentType.monthly,
        totalInstallments: 6,
        startDate: ago(120),
        installments: [
          Installment(id: 1, dueDate: moAgo(3), amount: 108333, status: InstallmentStatus.paid),
          Installment(id: 2, dueDate: moAgo(2), amount: 108333, status: InstallmentStatus.paid),
          Installment(id: 3, dueDate: moAgo(1), amount: 108333, status: InstallmentStatus.overdue),
          Installment(id: 4, dueDate: now, amount: 108333, status: InstallmentStatus.overdue),
          Installment(id: 5, dueDate: moFwd(1), amount: 108333, status: InstallmentStatus.pending),
          Installment(id: 6, dueDate: moFwd(2), amount: 108333, status: InstallmentStatus.pending),
        ],
      ),
      Loan(
        id: '2',
        borrower: const Borrower(name: 'Carlos Ruiz', contact: 'Carlitos', email: 'carlos@mail.com', phone: '+57 310 987 6543'),
        amount: 200000,
        interestRate: 8,
        installmentType: InstallmentType.weekly,
        totalInstallments: 4,
        startDate: ago(28),
        installments: [
          Installment(id: 1, dueDate: ago(21), amount: 66000, status: InstallmentStatus.paid),
          Installment(id: 2, dueDate: ago(14), amount: 66000, status: InstallmentStatus.paid),
          Installment(id: 3, dueDate: ago(7), amount: 66000, status: InstallmentStatus.paid),
          Installment(id: 4, dueDate: now, amount: 66000, status: InstallmentStatus.paid),
        ],
      ),
      Loan(
        id: '3',
        borrower: const Borrower(name: 'Sofía Martínez', contact: 'Sofi', phone: '+57 315 555 1234'),
        amount: 1000000,
        interestRate: 3,
        installmentType: InstallmentType.monthly,
        totalInstallments: 12,
        startDate: moAgo(2),
        installments: List.generate(
          12,
          (i) => Installment(
            id: i + 1,
            dueDate: moFwd(i - 1),
            amount: 113333,
            status: i < 2 ? InstallmentStatus.paid : InstallmentStatus.pending,
          ),
        ),
      ),
      Loan(
        id: '4',
        borrower: const Borrower(name: 'Juan Pérez', contact: 'Juan', email: 'juan@gmail.com', phone: '+57 320 444 9876'),
        amount: 300000,
        interestRate: 6,
        installmentType: InstallmentType.monthly,
        totalInstallments: 3,
        startDate: moAgo(3),
        installments: [
          Installment(id: 1, dueDate: moAgo(2), amount: 118000, status: InstallmentStatus.overdue),
          Installment(id: 2, dueDate: moAgo(1), amount: 118000, status: InstallmentStatus.overdue),
          Installment(id: 3, dueDate: now, amount: 118000, status: InstallmentStatus.overdue),
        ],
      ),
    ];
  }
}
