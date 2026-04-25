import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum _AuthMode { login, register, forgot }

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  _AuthMode _mode = _AuthMode.login;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  // Login fields
  final _loginEmailCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  bool _showLoginPass = false;
  String? _loginError;

  // Register fields
  final _regUserCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();
  final _regConfirmCtrl = TextEditingController();
  bool _showRegPass = false;
  String? _regError;

  // Forgot fields
  final _forgotEmailCtrl = TextEditingController();
  bool _forgotSent = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _loginEmailCtrl.dispose();
    _loginPassCtrl.dispose();
    _regUserCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPassCtrl.dispose();
    _regConfirmCtrl.dispose();
    _forgotEmailCtrl.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode mode) {
    _animController.reverse().then((_) {
      setState(() {
        _mode = mode;
        _loginError = null;
        _regError = null;
        _forgotSent = false;
      });
      _animController.forward();
    });
  }

  int _passwordStrength(String p) {
    int s = 0;
    if (p.length >= 8) s++;
    if (p.contains(RegExp(r'[A-Z]'))) s++;
    if (p.contains(RegExp(r'[0-9]'))) s++;
    if (p.contains(RegExp(r'[^A-Za-z0-9]'))) s++;
    return s;
  }

  void _handleLogin() {
    if (_loginEmailCtrl.text.isEmpty || _loginPassCtrl.text.isEmpty) {
      setState(() => _loginError = 'Completa todos los campos');
      return;
    }
    context.read<AppProvider>().login(_loginEmailCtrl.text.trim());
  }

  void _handleRegister() {
    if (_regUserCtrl.text.isEmpty || _regEmailCtrl.text.isEmpty ||
        _regPassCtrl.text.isEmpty || _regConfirmCtrl.text.isEmpty) {
      setState(() => _regError = 'Completa todos los campos');
      return;
    }
    if (_regPassCtrl.text != _regConfirmCtrl.text) {
      setState(() => _regError = 'Las contraseñas no coinciden');
      return;
    }
    if (_passwordStrength(_regPassCtrl.text) < 2) {
      setState(() => _regError = 'La contraseña es demasiado débil');
      return;
    }
    context.read<AppProvider>().login(_regEmailCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha:0.08), blurRadius: 32, offset: const Offset(0, 8))],
                ),
                clipBehavior: Clip.hardEdge,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BrandSection(),
                    if (_mode != _AuthMode.forgot) _TabRow(mode: _mode, onSwitch: _switchMode, border: border),
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: _buildForm(isDark, bg, border, textColor, muted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(bool isDark, Color bg, Color border, Color textColor, Color muted) {
    switch (_mode) {
      case _AuthMode.login:
        return _buildLoginForm(isDark, bg, border, textColor, muted);
      case _AuthMode.register:
        return _buildRegisterForm(isDark, bg, border, textColor, muted);
      case _AuthMode.forgot:
        return _buildForgotForm(isDark, bg, border, textColor, muted);
    }
  }

  Widget _buildLoginForm(bool isDark, Color bg, Color border, Color textColor, Color muted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AuthField(label: 'Correo electrónico', hint: 'tu@correo.com', controller: _loginEmailCtrl,
          keyboardType: TextInputType.emailAddress, icon: Icons.mail_outline_rounded, muted: muted, bg: bg, border: border, textColor: textColor),
        const SizedBox(height: 16),
        _AuthField(label: 'Contraseña', hint: '••••••••', controller: _loginPassCtrl,
          obscure: !_showLoginPass, icon: Icons.lock_outline_rounded, muted: muted, bg: bg, border: border, textColor: textColor,
          suffix: GestureDetector(
            onTap: () => setState(() => _showLoginPass = !_showLoginPass),
            child: Icon(_showLoginPass ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: muted),
          )),
        if (_loginError != null) ...[
          const SizedBox(height: 8),
          _ErrorBox(message: _loginError!),
        ],
        const SizedBox(height: 16),
        _PrimaryButton(label: 'Entrar', onPressed: _handleLogin),
        const SizedBox(height: 16),
        _Divider(muted: muted, border: border),
        const SizedBox(height: 16),
        _GoogleButton(border: border, textColor: textColor, bg: bg),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => _switchMode(_AuthMode.forgot),
            child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(color: AppColors.accent, fontSize: 13)),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm(bool isDark, Color bg, Color border, Color textColor, Color muted) {
    final strength = _passwordStrength(_regPassCtrl.text);
    final strengthColors = [AppColors.critical, AppColors.warning, Color(0xFFF59E0B), AppColors.paid, AppColors.paid];
    final strengthLabels = ['Muy débil', 'Débil', 'Regular', 'Fuerte', 'Muy fuerte'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AuthField(label: 'Nombre de usuario', hint: 'tu_usuario', controller: _regUserCtrl,
          icon: Icons.person_outline_rounded, muted: muted, bg: bg, border: border, textColor: textColor),
        const SizedBox(height: 16),
        _AuthField(label: 'Correo electrónico', hint: 'tu@correo.com', controller: _regEmailCtrl,
          keyboardType: TextInputType.emailAddress, icon: Icons.mail_outline_rounded, muted: muted, bg: bg, border: border, textColor: textColor),
        const SizedBox(height: 16),
        _AuthField(label: 'Contraseña', hint: '••••••••', controller: _regPassCtrl,
          obscure: !_showRegPass, icon: Icons.lock_outline_rounded, muted: muted, bg: bg, border: border, textColor: textColor,
          suffix: GestureDetector(
            onTap: () => setState(() => _showRegPass = !_showRegPass),
            child: Icon(_showRegPass ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: muted),
          ),
          onChanged: (_) => setState(() {})),
        if (_regPassCtrl.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: List.generate(4, (i) => Expanded(
              child: Container(
                height: 3, margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: i < strength ? strengthColors[strength] : border,
                ),
              ),
            )),
          ),
          const SizedBox(height: 4),
          Text(strength > 0 ? strengthLabels[strength] : '', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: strengthColors[strength.clamp(0, 4)])),
        ],
        const SizedBox(height: 16),
        _AuthField(label: 'Repetir contraseña', hint: '••••••••', controller: _regConfirmCtrl,
          obscure: true, icon: Icons.lock_outline_rounded, muted: muted, bg: bg, border: border, textColor: textColor,
          errorBorder: _regConfirmCtrl.text.isNotEmpty && _regConfirmCtrl.text != _regPassCtrl.text,
          suffix: _regConfirmCtrl.text.isNotEmpty && _regConfirmCtrl.text == _regPassCtrl.text
              ? const Icon(Icons.check_circle_outline_rounded, size: 18, color: AppColors.paid)
              : null,
          onChanged: (_) => setState(() {})),
        if (_regError != null) ...[
          const SizedBox(height: 8),
          _ErrorBox(message: _regError!),
        ],
        const SizedBox(height: 16),
        _PrimaryButton(label: 'Registrarse', onPressed: _handleRegister),
        const SizedBox(height: 16),
        _Divider(muted: muted, border: border),
        const SizedBox(height: 16),
        _GoogleButton(border: border, textColor: textColor, bg: bg),
      ],
    );
  }

  Widget _buildForgotForm(bool isDark, Color bg, Color border, Color textColor, Color muted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _switchMode(_AuthMode.login),
          child: Row(children: [
            Icon(Icons.chevron_left_rounded, color: muted, size: 20),
            Text('Volver', style: TextStyle(color: muted, fontSize: 13)),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Restablecer contraseña', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: textColor)),
        const SizedBox(height: 8),
        Text('Ingresa tu correo y te enviaremos un enlace para restablecer tu contraseña.',
          style: TextStyle(fontSize: 13, color: muted, height: 1.5)),
        const SizedBox(height: 20),
        if (!_forgotSent) ...[
          _AuthField(label: 'Correo electrónico', hint: 'tu@correo.com', controller: _forgotEmailCtrl,
            keyboardType: TextInputType.emailAddress, icon: Icons.mail_outline_rounded, muted: muted, bg: bg, border: border, textColor: textColor),
          const SizedBox(height: 16),
          _PrimaryButton(label: 'Enviar enlace', onPressed: () {
            if (_forgotEmailCtrl.text.isNotEmpty) setState(() => _forgotSent = true);
          }),
        ] else ...[
          Center(
            child: Column(children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accentDim),
                child: const Icon(Icons.mail_outline_rounded, color: AppColors.accent, size: 28),
              ),
              const SizedBox(height: 16),
              Text('¡Enlace enviado! Revisa tu correo ${_forgotEmailCtrl.text}.',
                style: TextStyle(fontSize: 14, color: muted, height: 1.5), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              _PrimaryButton(label: 'Volver al inicio', onPressed: () => _switchMode(_AuthMode.login)),
            ]),
          ),
        ],
      ],
    );
  }
}

class _BrandSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      color: AppColors.dark,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha:0.35), blurRadius: 20, spreadRadius: 2)],
            ),
            child: ClipOval(
              child: Image.asset('assets/icon/Kitty_Prestamos_ICON.png', width: 76, height: 76, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 12),
          const Text('KittyPréstamos', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.3)),
          const SizedBox(height: 4),
          Text('Gestión de préstamos simple y segura', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha:0.4))),
        ],
      ),
    );
  }
}

class _TabRow extends StatelessWidget {
  final _AuthMode mode;
  final void Function(_AuthMode) onSwitch;
  final Color border;

  const _TabRow({required this.mode, required this.onSwitch, required this.border});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
      child: Row(children: [
        _Tab(label: 'Iniciar sesión', active: mode == _AuthMode.login, onTap: () => onSwitch(_AuthMode.login)),
        _Tab(label: 'Registrarse', active: mode == _AuthMode.register, onTap: () => onSwitch(_AuthMode.register)),
      ]),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Tab({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: active ? AppColors.accent : Colors.transparent, width: 2)),
          ),
          child: Text(label, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? AppColors.accent : Colors.grey)),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType keyboardType;
  final IconData icon;
  final Widget? suffix;
  final Color muted;
  final Color bg;
  final Color border;
  final Color textColor;
  final bool errorBorder;
  final void Function(String)? onChanged;

  const _AuthField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
    required this.muted,
    required this.bg,
    required this.border,
    required this.textColor,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.suffix,
    this.errorBorder = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: muted, letterSpacing: 0.2)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: TextStyle(fontSize: 14, color: textColor),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: muted.withValues(alpha:0.6), fontSize: 14),
            filled: true,
            fillColor: bg,
            prefixIcon: Padding(padding: const EdgeInsets.only(left: 12, right: 8), child: Icon(icon, size: 16, color: muted)),
            prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
            suffixIcon: suffix != null ? Padding(padding: const EdgeInsets.only(right: 12), child: suffix) : null,
            suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 0),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: errorBorder ? AppColors.accent : border, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _PrimaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.dark,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.2)),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final Color muted;
  final Color border;
  const _Divider({required this.muted, required this.border});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Container(height: 1, color: border)),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('o', style: TextStyle(fontSize: 11, color: muted))),
      Expanded(child: Container(height: 1, color: border)),
    ]);
  }
}

class _GoogleButton extends StatelessWidget {
  final Color border;
  final Color textColor;
  final Color bg;
  const _GoogleButton({required this.border, required this.textColor, required this.bg});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: SizedBox(
          width: 17, height: 17,
          child: CustomPaint(painter: _GoogleLogoPainter()),
        ),
        label: const Text('Continuar con Google', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          side: BorderSide(color: border, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: bg,
        ),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..style = PaintingStyle.fill;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(Rect.fromLTWH(0, 0, w, h), -1.1, 1.7, true, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(Rect.fromLTWH(0, 0, w, h), 0.6, 1.5, true, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(Rect.fromLTWH(0, 0, w, h), 2.1, 1.0, true, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(Rect.fromLTWH(0, 0, w, h), 3.1, 1.1, true, paint);

    paint.color = Colors.white;
    canvas.drawCircle(Offset(w / 2, h / 2), w * 0.28, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppColors.accentDim, borderRadius: BorderRadius.circular(8)),
      child: Text(message, style: const TextStyle(color: AppColors.accent, fontSize: 12)),
    );
  }
}
