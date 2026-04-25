import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/loan.dart';
import '../../models/borrower.dart';
import '../../models/installment.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

class NewLoanScreen extends StatefulWidget {
  const NewLoanScreen({super.key});

  @override
  State<NewLoanScreen> createState() => _NewLoanScreenState();
}

class _NewLoanScreenState extends State<NewLoanScreen> {
  int _step = 1;
  bool _success = false;

  // Step 1 — borrower
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  Map<String, String?> _errors = {};

  // Step 2 — loan
  final _amountCtrl = TextEditingController();
  final _installmentsCtrl = TextEditingController();
  final _interestCtrl = TextEditingController();
  InstallmentType _loanType = InstallmentType.monthly;
  String? _savedBorrowerName = '';

  final _fmt = NumberFormat.currency(locale: 'es_CO', symbol: '\$', decimalDigits: 0);

  double get _principal => double.tryParse(_amountCtrl.text) ?? 0;
  double get _rate => double.tryParse(_interestCtrl.text) ?? 0;
  int get _n => int.tryParse(_installmentsCtrl.text) ?? 0;
  double get _installmentAmount => _n > 0 ? (_principal / _n) + (_principal * _rate / 100) : 0;
  double get _totalReceive => _installmentAmount * _n;
  double get _profit => _totalReceive - _principal;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    _installmentsCtrl.dispose();
    _interestCtrl.dispose();
    super.dispose();
  }

  void _initStep2() {
    final settings = context.read<AppProvider>().settings;
    if (settings.defaultInterest.enabled) {
      _interestCtrl.text = settings.defaultInterest.value.toString();
    }
  }

  bool _validateStep1() {
    final e = <String, String?>{};
    if (_nameCtrl.text.trim().isEmpty) e['name'] = 'Requerido';
    if (_phoneCtrl.text.trim().isEmpty) e['phone'] = 'Requerido';
    setState(() => _errors = e);
    return e.isEmpty;
  }

  bool _validateStep2() {
    final e = <String, String?>{};
    if (_principal <= 0) e['amount'] = 'Ingresa un monto válido';
    if (_n <= 0) e['installments'] = 'Ingresa número de cuotas';
    final settings = context.read<AppProvider>().settings;
    if (!settings.defaultInterest.enabled && _interestCtrl.text.isEmpty) e['interestRate'] = 'Ingresa la tasa';
    setState(() => _errors = e);
    return e.isEmpty;
  }

  void _submit() {
    if (!_validateStep2()) return;
    final now = DateTime.now();
    final installments = List.generate(_n, (i) {
      DateTime due;
      if (_loanType == InstallmentType.monthly) {
        due = DateTime(now.year, now.month + i + 1, now.day);
      } else {
        due = now.add(Duration(days: (i + 1) * 7));
      }
      return Installment(id: i + 1, dueDate: due, amount: _installmentAmount, status: InstallmentStatus.pending);
    });

    final loan = Loan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      borrower: Borrower(name: _nameCtrl.text.trim(), contact: _contactCtrl.text.trim(),
        email: _emailCtrl.text.trim(), phone: _phoneCtrl.text.trim()),
      amount: _principal,
      interestRate: _rate,
      installmentType: _loanType,
      totalInstallments: _n,
      startDate: now,
      installments: installments,
    );

    _savedBorrowerName = _nameCtrl.text.trim();
    context.read<AppProvider>().addLoan(loan);
    setState(() => _success = true);

    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      _resetForm();
    });
  }

  void _resetForm() {
    setState(() {
      _success = false;
      _step = 1;
      _errors = {};
    });
    _nameCtrl.clear();
    _contactCtrl.clear();
    _emailCtrl.clear();
    _phoneCtrl.clear();
    _amountCtrl.clear();
    _installmentsCtrl.clear();
    _interestCtrl.clear();
    _loanType = InstallmentType.monthly;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    if (_success) return _SuccessOverlay(name: _savedBorrowerName ?? '', bg: bg);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(children: [
          _Header(step: _step, border: border, muted: muted, textColor: textColor),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              child: _step == 1 ? _buildStep1(bg, border, textColor, muted) : _buildStep2(bg, border, card, textColor, muted),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildStep1(Color bg, Color border, Color textColor, Color muted) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _NLField(label: 'Nombre completo *', hint: 'Ej: María García', controller: _nameCtrl,
        error: _errors['name'], bg: bg, border: border, textColor: textColor, muted: muted,
        onChanged: (_) => setState(() => _errors.remove('name'))),
      const SizedBox(height: 16),
      _NLField(label: 'Alias / apodo', hint: 'Cómo lo conoces', controller: _contactCtrl,
        bg: bg, border: border, textColor: textColor, muted: muted),
      const SizedBox(height: 16),
      _NLField(label: 'Correo electrónico', hint: 'correo@ejemplo.com', controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress, bg: bg, border: border, textColor: textColor, muted: muted),
      const SizedBox(height: 16),
      _NLField(label: 'Teléfono *', hint: '+57 300 000 0000', controller: _phoneCtrl,
        keyboardType: TextInputType.phone, error: _errors['phone'],
        bg: bg, border: border, textColor: textColor, muted: muted,
        onChanged: (_) => setState(() => _errors.remove('phone'))),
      const SizedBox(height: 24),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            if (_validateStep1()) {
              setState(() => _step = 2);
              _initStep2();
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.dark, foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('Siguiente', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 16),
          ]),
        ),
      ),
    ]);
  }

  Widget _buildStep2(Color bg, Color border, Color card, Color textColor, Color muted) {
    final settings = context.watch<AppProvider>().settings;
    final showCalc = _principal > 0 && _n > 0;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _NLField(label: 'Monto prestado (COP) *', hint: '500000', controller: _amountCtrl,
        keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        error: _errors['amount'], bg: bg, border: border, textColor: textColor, muted: muted,
        onChanged: (_) { setState(() => _errors.remove('amount')); }),
      const SizedBox(height: 16),

      Text('Tipo de cuota *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: muted)),
      const SizedBox(height: 6),
      Row(children: [
        Expanded(child: _TypeBtn(label: 'Mensual', active: _loanType == InstallmentType.monthly, border: border,
          onTap: () => setState(() => _loanType = InstallmentType.monthly))),
        const SizedBox(width: 8),
        Expanded(child: _TypeBtn(label: 'Semanal', active: _loanType == InstallmentType.weekly, border: border,
          onTap: () => setState(() => _loanType = InstallmentType.weekly))),
      ]),
      const SizedBox(height: 16),

      _NLField(label: 'Número de cuotas *', hint: '6', controller: _installmentsCtrl,
        keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        error: _errors['installments'], bg: bg, border: border, textColor: textColor, muted: muted,
        onChanged: (_) { setState(() => _errors.remove('installments')); }),
      const SizedBox(height: 16),

      _NLField(
        label: 'Interés por cuota (%)${settings.defaultInterest.enabled ? ' · Por defecto' : ' *'}',
        hint: '5', controller: _interestCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        readOnly: settings.defaultInterest.enabled,
        error: _errors['interestRate'],
        disabledBg: settings.defaultInterest.enabled ? border : null,
        bg: bg, border: border, textColor: textColor, muted: muted,
        onChanged: (_) { setState(() => _errors.remove('interestRate')); }),
      const SizedBox(height: 16),

      if (showCalc) ...[
        Container(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
          child: Column(children: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 12), child:
              Text('Resumen del préstamo', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: muted, letterSpacing: 0.5))),
            _CalcRow(label: 'Cuota ${_loanType == InstallmentType.monthly ? "mensual" : "semanal"}', value: _fmt.format(_installmentAmount), textColor: textColor, muted: muted),
            _CalcRow(label: 'Total a recibir', value: _fmt.format(_totalReceive), color: AppColors.accent, textColor: textColor, muted: muted),
            _CalcRow(label: 'Ganancia neta', value: _fmt.format(_profit), color: AppColors.paid, textColor: textColor, muted: muted, last: true),
          ]),
        ),
        const SizedBox(height: 16),
      ],

      Row(children: [
        GestureDetector(
          onTap: () => setState(() => _step = 1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: border, width: 1.5)),
            child: const Icon(Icons.arrow_back_rounded, size: 16),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dark, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
            child: const Text('Registrar préstamo', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ),
      ]),
    ]);
  }
}

class _Header extends StatelessWidget {
  final int step;
  final Color border;
  final Color muted;
  final Color textColor;

  const _Header({required this.step, required this.border, required this.muted, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.cardDark : AppColors.cardLight,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Nuevo préstamo', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: textColor)),
        const SizedBox(height: 16),
        Row(children: [
          _StepDot(active: step >= 1),
          Expanded(child: Container(height: 2, color: step >= 2 ? AppColors.accent : border)),
          _StepDot(active: step >= 2),
        ]),
        const SizedBox(height: 8),
        Text(step == 1 ? '1 · Datos del prestatario' : '2 · Detalles del préstamo',
          style: TextStyle(fontSize: 12, color: muted, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _StepDot extends StatelessWidget {
  final bool active;
  const _StepDot({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(width: 10, height: 10, decoration: BoxDecoration(
      shape: BoxShape.circle, color: active ? AppColors.accent : Theme.of(context).dividerColor));
  }
}

class _NLField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? error;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final Color bg;
  final Color? disabledBg;
  final Color border;
  final Color textColor;
  final Color muted;
  final void Function(String)? onChanged;

  const _NLField({
    required this.label, required this.hint, required this.controller,
    required this.bg, required this.border, required this.textColor, required this.muted,
    this.error, this.keyboardType = TextInputType.text, this.inputFormatters,
    this.readOnly = false, this.disabledBg, this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: muted)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        readOnly: readOnly,
        onChanged: onChanged,
        style: TextStyle(fontSize: 14, color: textColor),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: muted.withValues(alpha:0.6), fontSize: 14),
          filled: true,
          fillColor: disabledBg ?? bg,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: error != null ? AppColors.accent : border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
        ),
      ),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 4),
        child: Text(error!, style: const TextStyle(color: AppColors.accent, fontSize: 12))),
    ]);
  }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final Color border;
  final VoidCallback onTap;

  const _TypeBtn({required this.label, required this.active, required this.border, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.dark : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? AppColors.dark : border, width: 1.5),
        ),
        child: Text(label, textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: active ? Colors.white : Colors.grey)),
      ),
    );
  }
}

class _CalcRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final Color textColor;
  final Color muted;
  final bool last;

  const _CalcRow({required this.label, required this.value, required this.textColor, required this.muted, this.color, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: last ? Colors.transparent : Theme.of(context).dividerColor))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(fontSize: 13, color: muted)),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color ?? textColor)),
      ]),
    );
  }
}

class _SuccessOverlay extends StatelessWidget {
  final String name;
  final Color bg;

  const _SuccessOverlay({required this.name, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_circle_outline_rounded, color: AppColors.accent, size: 72),
            const SizedBox(height: 16),
            const Text('Préstamo registrado', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('El préstamo de $name fue guardado exitosamente.',
              style: const TextStyle(fontSize: 14, color: AppColors.mutedLight, height: 1.6), textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}
