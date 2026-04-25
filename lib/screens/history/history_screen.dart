import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/loan.dart';
import '../../models/installment.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

final _fmt = NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);
String fmtCOP(double v) => _fmt.format(v);

// ── Status colors ──────────────────────────────────────────────

Color statusColor(LoanStatus s) {
  switch (s) {
    case LoanStatus.completed: return AppColors.paid;
    case LoanStatus.critical: return AppColors.critical;
    case LoanStatus.warning: return AppColors.warning;
    case LoanStatus.active: return AppColors.active;
  }
}

Color statusBg(LoanStatus s) {
  switch (s) {
    case LoanStatus.completed: return AppColors.paidBg;
    case LoanStatus.critical: return AppColors.criticalBg;
    case LoanStatus.warning: return AppColors.warningBg;
    case LoanStatus.active: return AppColors.activeBg;
  }
}

Color statusBorder(LoanStatus s) {
  switch (s) {
    case LoanStatus.completed: return AppColors.paidBorder;
    case LoanStatus.critical: return AppColors.criticalBorder;
    case LoanStatus.warning: return AppColors.warningBorder;
    case LoanStatus.active: return AppColors.activeBorder;
  }
}

// ── History Screen ─────────────────────────────────────────────

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

enum _Filter { all, active, completed }

class _HistoryScreenState extends State<HistoryScreen> {
  _Filter _filter = _Filter.all;
  String _search = '';
  Loan? _selected;

  @override
  Widget build(BuildContext context) {
    final loans = context.watch<AppProvider>().loans;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_selected != null) {
      final current = loans.firstWhere((l) => l.id == _selected!.id, orElse: () => _selected!);
      return LoanDetailScreen(
        loan: current,
        onBack: () => setState(() => _selected = null),
        isDark: isDark,
      );
    }

    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    final filtered = loans.where((l) {
      final matchFilter = _filter == _Filter.all ||
        (_filter == _Filter.active && l.status != LoanStatus.completed) ||
        (_filter == _Filter.completed && l.status == LoanStatus.completed);
      final q = _search.toLowerCase().trim();
      final matchSearch = q.isEmpty ||
        l.borrower.name.toLowerCase().contains(q) ||
        l.borrower.contact.toLowerCase().contains(q);
      return matchFilter && matchSearch;
    }).toList();

    final totalLent = loans.fold(0.0, (s, l) => s + l.amount);
    final totalPending = loans.fold(0.0, (s, l) => s + l.remaining);
    final totalOverdue = loans.fold(0.0, (s, l) =>
      s + l.installments.where((i) => i.status == InstallmentStatus.overdue).fold(0.0, (a, i) => a + i.amount));
    final totalProfit = loans.fold(0.0, (s, l) => s + l.profit);

    final counts = {
      'active': loans.where((l) => l.status == LoanStatus.active).length,
      'warning': loans.where((l) => l.status == LoanStatus.warning).length,
      'critical': loans.where((l) => l.status == LoanStatus.critical).length,
      'completed': loans.where((l) => l.status == LoanStatus.completed).length,
    };

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 14),
            decoration: BoxDecoration(color: card, border: Border(bottom: BorderSide(color: border))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic, children: [
                Text('Historial', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: textColor)),
                Text('${loans.length} préstamo${loans.length != 1 ? "s" : ""}',
                  style: TextStyle(fontSize: 13, color: muted)),
              ]),
              const SizedBox(height: 12),
              // Search bar
              Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: border, width: 1.5)),
                child: Row(children: [
                  Padding(padding: const EdgeInsets.only(left: 12), child: Icon(Icons.search_rounded, size: 16, color: muted)),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      style: TextStyle(fontSize: 14, color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Buscar por nombre o apodo…',
                        hintStyle: TextStyle(color: muted.withValues(alpha:0.6), fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        filled: false,
                      ),
                    ),
                  ),
                  if (_search.isNotEmpty)
                    GestureDetector(
                      onTap: () => setState(() => _search = ''),
                      child: Padding(padding: const EdgeInsets.only(right: 10), child: Icon(Icons.close_rounded, size: 14, color: muted)),
                    ),
                ]),
              ),
              const SizedBox(height: 10),
              // Filters
              Row(children: [
                _FilterChip(label: 'Todos', active: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all), border: border),
                const SizedBox(width: 8),
                _FilterChip(label: 'Activos', active: _filter == _Filter.active, onTap: () => setState(() => _filter = _Filter.active), border: border),
                const SizedBox(width: 8),
                _FilterChip(label: 'Pagados', active: _filter == _Filter.completed, onTap: () => setState(() => _filter = _Filter.completed), border: border),
              ]),
            ]),
          ),

          // Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
              children: [
                // Summary cards (only when showing all)
                if (_search.isEmpty && _filter == _Filter.all) ...[
                  GridView.count(
                    crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
                    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.6,
                    children: [
                      _SummaryCard(label: 'Total prestado', value: fmtCOP(totalLent), color: textColor,
                        icon: const Icon(Icons.account_balance_wallet_outlined, size: 18, color: AppColors.mutedLight)),
                      _SummaryCard(label: 'Por cobrar', value: fmtCOP(totalPending), color: AppColors.critical,
                        icon: const Icon(Icons.schedule_outlined, size: 18, color: AppColors.critical)),
                      _SummaryCard(label: 'En mora', value: fmtCOP(totalOverdue), color: AppColors.warning,
                        icon: const Icon(Icons.warning_amber_outlined, size: 18, color: AppColors.warning)),
                      _SummaryCard(label: 'Ganancia total', value: fmtCOP(totalProfit), color: AppColors.paid,
                        icon: const Icon(Icons.trending_up_rounded, size: 18, color: AppColors.paid)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (loans.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(13), border: Border.all(color: border)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Estado de cartera', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor, letterSpacing: 0.6)),
                        const SizedBox(height: 12),
                        Row(children: [
                          _PortfolioStat(count: counts['active']!, label: 'Al día', color: AppColors.active, border: border),
                          _PortfolioStat(count: counts['warning']!, label: 'Atrasado', color: AppColors.warning, border: border),
                          _PortfolioStat(count: counts['critical']!, label: 'Crítico', color: AppColors.critical, border: border),
                          _PortfolioStat(count: counts['completed']!, label: 'Pagados', color: AppColors.paid, border: border, last: true),
                        ]),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: SizedBox(
                            height: 5,
                            child: Row(children: [
                              if ((counts['active'] ?? 0) > 0) Expanded(flex: counts['active']!, child: Container(color: AppColors.active)),
                              if ((counts['warning'] ?? 0) > 0) Expanded(flex: counts['warning']!, child: Container(color: AppColors.warning)),
                              if ((counts['critical'] ?? 0) > 0) Expanded(flex: counts['critical']!, child: Container(color: AppColors.critical)),
                              if ((counts['completed'] ?? 0) > 0) Expanded(flex: counts['completed']!, child: Container(color: AppColors.paid)),
                            ]),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Text('Todos los préstamos', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor, letterSpacing: 0.6)),
                    const SizedBox(height: 10),
                  ],
                ],

                if (_search.isNotEmpty || _filter != _Filter.all) ...[
                  Text('${filtered.length} resultado${filtered.length != 1 ? "s" : ""}${_search.isNotEmpty ? ' para "$_search"' : ""}',
                    style: TextStyle(fontSize: 12, color: muted)),
                  const SizedBox(height: 12),
                ],

                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(children: [
                      Icon(Icons.description_outlined, size: 40, color: border),
                      const SizedBox(height: 12),
                      Text(_search.isNotEmpty ? 'Sin resultados para esa búsqueda' : 'No hay préstamos aquí',
                        style: TextStyle(fontSize: 14, color: muted)),
                    ]),
                  ),

                ...filtered.map((loan) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LoanCard(
                    loan: loan,
                    card: card, border: border, textColor: textColor, muted: muted,
                    onTap: () => setState(() => _selected = loan),
                  ),
                )),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color border;

  const _FilterChip({required this.label, required this.active, required this.onTap, required this.border});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.dark : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.dark : border, width: 1.5),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: active ? Colors.white : Colors.grey)),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Widget icon;

  const _SummaryCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(13), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        icon,
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 10, color: muted, letterSpacing: 0.5)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

class _PortfolioStat extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final Color border;
  final bool last;

  const _PortfolioStat({required this.count, required this.label, required this.color, required this.border, this.last = false});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).brightness == Brightness.dark ? AppColors.mutedDark : AppColors.mutedLight;
    return Expanded(
      child: Container(
        decoration: BoxDecoration(border: Border(right: BorderSide(color: last ? Colors.transparent : border))),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(children: [
          Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 10, color: muted, letterSpacing: 0.3), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Loan loan;
  final Color card;
  final Color border;
  final Color textColor;
  final Color muted;
  final VoidCallback onTap;

  const _LoanCard({required this.loan, required this.card, required this.border,
    required this.textColor, required this.muted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final st = loan.status;
    final progress = loan.paidCount / loan.totalInstallments;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(15), border: Border.all(color: border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Top row
          Row(children: [
            _Avatar(name: loan.borrower.name),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(loan.borrower.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textColor)),
              const SizedBox(height: 2),
              Text('${fmtCOP(loan.amount)} · ${loan.totalInstallments} cuotas ${loan.installmentType == InstallmentType.monthly ? "mens." : "sem."}',
                style: TextStyle(fontSize: 12, color: muted)),
            ])),
            _StatusPill(loan: loan),
          ]),
          const SizedBox(height: 10),
          // Interest row
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.activeBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.activeBorder),
              ),
              child: Text('${loan.interestRate.toStringAsFixed(loan.interestRate % 1 == 0 ? 0 : 1)}% int.',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.active)),
            ),
            const SizedBox(width: 6),
            Text('· ${fmtCOP(loan.interestPerInstallment)} / cuota', style: TextStyle(fontSize: 12, color: muted)),
          ]),
          const SizedBox(height: 10),
          // Progress bar
          Row(children: [
            Expanded(child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress, minHeight: 4,
                backgroundColor: border,
                valueColor: AlwaysStoppedAnimation(statusColor(st)),
              ),
            )),
            const SizedBox(width: 10),
            Text('${loan.paidCount}/${loan.totalInstallments}', style: TextStyle(fontSize: 11, color: muted)),
          ]),
          const SizedBox(height: 10),
          // Bottom row
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: 'Por cobrar: ', style: TextStyle(fontSize: 13, color: muted)),
              TextSpan(text: fmtCOP(loan.remaining), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: statusColor(st))),
            ])),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.paidBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.paidBorder),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Ganancia: ', style: TextStyle(fontSize: 11, color: AppColors.paid.withValues(alpha:0.8), fontWeight: FontWeight.w400)),
                  Text(fmtCOP(loan.profit), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.paid)),
                ]),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 16, color: muted),
            ]),
          ]),
        ]),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  const _Avatar({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42, height: 42,
      decoration: const BoxDecoration(color: AppColors.dark, shape: BoxShape.circle),
      child: Center(child: Text(name.substring(0, 1).toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700))),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final Loan loan;
  const _StatusPill({required this.loan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: statusBg(loan.status),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusBorder(loan.status)),
      ),
      child: Text(loan.statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor(loan.status))),
    );
  }
}

// ── Loan Detail Screen ─────────────────────────────────────────

class LoanDetailScreen extends StatelessWidget {
  final Loan loan;
  final VoidCallback onBack;
  final bool isDark;

  const LoanDetailScreen({super.key, required this.loan, required this.onBack, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;
    final st = loan.status;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: card, border: Border(bottom: BorderSide(color: border))),
            child: Row(children: [
              GestureDetector(
                onTap: onBack,
                child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.arrow_back_rounded, color: textColor, size: 22)),
              ),
              const SizedBox(width: 12),
              _Avatar(name: loan.borrower.name),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(loan.borrower.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: textColor)),
                const SizedBox(height: 4),
                _StatusPill(loan: loan),
              ])),
            ]),
          ),

          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                // Info card
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(13), border: Border.all(color: border)),
                  child: Column(children: [
                    if (loan.borrower.phone.isNotEmpty)
                      _InfoRow(icon: Icons.phone_outlined, label: 'Teléfono', value: loan.borrower.phone, border: border, muted: muted, textColor: textColor),
                    if (loan.borrower.email.isNotEmpty)
                      _InfoRow(icon: Icons.mail_outline_rounded, label: 'Correo', value: loan.borrower.email, border: border, muted: muted, textColor: textColor),
                    _InfoRow(icon: Icons.calendar_today_outlined, label: 'Inicio',
                      value: DateFormat('dd/MM/yyyy').format(loan.startDate), border: border, muted: muted, textColor: textColor),
                    _InfoRow(icon: Icons.repeat_rounded, label: 'Frecuencia',
                      value: loan.installmentType == InstallmentType.monthly ? 'Mensual' : 'Semanal',
                      border: border, muted: muted, textColor: textColor, last: true),
                  ]),
                ),
                const SizedBox(height: 14),

                // Financial grid
                GridView.count(
                  crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10,
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.7,
                  children: [
                    _FinCard(label: 'Prestado', value: fmtCOP(loan.amount), color: textColor, bg: bg, border: border, muted: muted),
                    _FinCard(label: 'Por cobrar', value: fmtCOP(loan.remaining), color: AppColors.critical, bg: bg, border: border, muted: muted),
                    _FinCard(label: 'Total recibir', value: fmtCOP(loan.totalToReceive), color: textColor, bg: bg, border: border, muted: muted),
                    _FinCard(label: 'Ganancia total', value: fmtCOP(loan.profit), color: AppColors.paid, bg: bg, border: border, muted: muted),
                  ],
                ),
                const SizedBox(height: 10),
                // Wide interest cards
                Row(children: [
                  Expanded(child: _FinCard(label: 'Interés / cuota',
                    value: '${loan.interestRate.toStringAsFixed(loan.interestRate % 1 == 0 ? 0 : 1)}%  ·  ${fmtCOP(loan.interestPerInstallment)}',
                    color: AppColors.active, bg: bg, border: border, muted: muted)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _FinCard(label: 'Total intereses', value: fmtCOP(loan.profit),
                    color: AppColors.active, bg: bg, border: border, muted: muted)),
                ]),
                const SizedBox(height: 14),

                // Calculation breakdown
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(13), border: Border.all(color: border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('¿Cómo se calcula la ganancia?',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor, letterSpacing: 0.6)),
                    const SizedBox(height: 14),
                    _CalcLine(label: 'Monto prestado', value: fmtCOP(loan.amount), muted: muted, textColor: textColor, border: border),
                    _CalcLine(label: 'Interés por cuota (${loan.interestRate.toStringAsFixed(loan.interestRate % 1 == 0 ? 0 : 1)}%)',
                      value: fmtCOP(loan.interestPerInstallment), op: '×', highlight: true, muted: muted, textColor: textColor, border: border),
                    _CalcLine(label: 'Número de cuotas', value: '${loan.totalInstallments}', op: '×', muted: muted, textColor: textColor, border: border),
                    const SizedBox(height: 4),
                    Container(height: 2, decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(height: 4),
                    _CalcLine(label: 'Total intereses', value: fmtCOP(loan.profit), bold: true, accent: true, muted: muted, textColor: textColor, border: border),
                    _CalcLine(label: 'Total a recibir', value: fmtCOP(loan.totalToReceive), bold: true, last: true, muted: muted, textColor: textColor, border: border),
                  ]),
                ),
                const SizedBox(height: 14),

                // Progress
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(13), border: Border.all(color: border)),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Progreso de pago', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor, letterSpacing: 0.6)),
                      Text('${loan.paidCount} de ${loan.totalInstallments}', style: TextStyle(fontSize: 12, color: muted)),
                    ]),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: loan.paidCount / loan.totalInstallments, minHeight: 7,
                        backgroundColor: border,
                        valueColor: AlwaysStoppedAnimation(statusColor(st)),
                      ),
                    ),
                    if (loan.overdueCount > 0) ...[
                      const SizedBox(height: 8),
                      Text('${loan.overdueCount} cuota${loan.overdueCount > 1 ? "s" : ""} atrasada${loan.overdueCount > 1 ? "s" : ""}',
                        style: const TextStyle(fontSize: 12, color: AppColors.critical, fontWeight: FontWeight.w500)),
                    ],
                  ]),
                ),
                const SizedBox(height: 14),

                // Installments
                Row(children: [
                  Text('Cuotas', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor, letterSpacing: 0.6)),
                  const SizedBox(width: 6),
                  Text('· toca para cambiar estado', style: TextStyle(fontSize: 11, color: muted)),
                ]),
                const SizedBox(height: 10),
                ...loan.installments.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _InstallmentCard(inst: e.value, index: e.key, loan: loan, border: border, textColor: textColor, muted: muted),
                )),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color border;
  final Color muted;
  final Color textColor;
  final bool last;

  const _InfoRow({required this.icon, required this.label, required this.value,
    required this.border, required this.muted, required this.textColor, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: last ? Colors.transparent : border))),
      child: Row(children: [
        Icon(icon, size: 14, color: muted),
        const SizedBox(width: 10),
        SizedBox(width: 72, child: Text(label, style: TextStyle(fontSize: 12, color: muted))),
        Expanded(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textColor))),
      ]),
    );
  }
}

class _FinCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;
  final Color border;
  final Color muted;

  const _FinCard({required this.label, required this.value, required this.color,
    required this.bg, required this.border, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 10, color: muted, letterSpacing: 0.5)),
        const SizedBox(height: 5),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color), overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}

class _CalcLine extends StatelessWidget {
  final String label;
  final String value;
  final String? op;
  final bool bold;
  final bool accent;
  final bool highlight;
  final bool last;
  final Color muted;
  final Color textColor;
  final Color border;

  const _CalcLine({required this.label, required this.value, required this.muted,
    required this.textColor, required this.border, this.op, this.bold = false,
    this.accent = false, this.highlight = false, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: last ? Colors.transparent : border)),
        color: highlight ? AppColors.activeBg : Colors.transparent,
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          if (op != null) SizedBox(width: 20, child: Text(op!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: muted))),
          if (op == null) const SizedBox(width: 20),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 13, color: muted, fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
        ]),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: accent ? AppColors.paid : textColor)),
      ]),
    );
  }
}

class _InstallmentCard extends StatelessWidget {
  final Installment inst;
  final int index;
  final Loan loan;
  final Color border;
  final Color textColor;
  final Color muted;

  const _InstallmentCard({required this.inst, required this.index, required this.loan,
    required this.border, required this.textColor, required this.muted});

  Color get _color {
    switch (inst.status) {
      case InstallmentStatus.paid: return AppColors.paid;
      case InstallmentStatus.overdue: return AppColors.critical;
      case InstallmentStatus.pending: return muted;
    }
  }

  Color get _bg {
    switch (inst.status) {
      case InstallmentStatus.paid: return AppColors.paidBg;
      case InstallmentStatus.overdue: return AppColors.criticalBg;
      case InstallmentStatus.pending: return Colors.transparent;
    }
  }

  Color get _borderColor {
    switch (inst.status) {
      case InstallmentStatus.paid: return AppColors.paidBorder;
      case InstallmentStatus.overdue: return AppColors.criticalBorder;
      case InstallmentStatus.pending: return border;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final updated = loan.copyWith(
          installments: loan.installments.map((i) => i.id == inst.id ? i.copyWith(status: i.nextStatus) : i).toList(),
        );
        context.read<AppProvider>().updateLoan(updated);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor, width: 1.5),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            SizedBox(width: 22, child: Text('#${index + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _color))),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(DateFormat('dd/MM/yyyy').format(inst.dueDate),
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textColor)),
              const SizedBox(height: 2),
              Text(inst.statusLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _color)),
            ]),
          ]),
          Text(fmtCOP(inst.amount),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: inst.status == InstallmentStatus.pending ? textColor : _color)),
        ]),
      ),
    );
  }
}
