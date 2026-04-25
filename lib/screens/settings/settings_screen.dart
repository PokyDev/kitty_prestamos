import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _editingUser = false;
  final _usernameCtrl = TextEditingController();
  String? _usernameError;
  bool _logoutConfirm = false;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.user!;
    final settings = provider.settings;
    final isDark = provider.themeMode == ThemeMode.dark;

    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            decoration: BoxDecoration(color: card, border: Border(bottom: BorderSide(color: border))),
            child: Row(children: [
              Text('Configuración', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: textColor)),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              children: [

                // ── Perfil ────────────────────────────────
                _SectionTitle(label: 'Perfil', icon: Icons.person_outline_rounded, muted: muted),
                _Card(card: card, border: border, children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _Avatar(name: user.username),
                      const SizedBox(width: 14),
                      Expanded(child: _editingUser
                        ? _EditUserForm(
                            ctrl: _usernameCtrl,
                            error: _usernameError,
                            onSave: () {
                              if (_usernameCtrl.text.trim().isEmpty) {
                                setState(() => _usernameError = 'El nombre no puede estar vacío');
                                return;
                              }
                              context.read<AppProvider>().updateUser(user.copyWith(username: _usernameCtrl.text.trim()));
                              setState(() { _editingUser = false; _usernameError = null; });
                            },
                            onCancel: () => setState(() { _editingUser = false; _usernameError = null; }),
                            bg: bg, border: border, textColor: textColor, muted: muted,
                          )
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(user.username, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                            const SizedBox(height: 3),
                            Text(user.email, style: TextStyle(fontSize: 13, color: muted)),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () { _usernameCtrl.text = user.username; setState(() => _editingUser = true); },
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.edit_outlined, size: 13, color: AppColors.accent),
                                const SizedBox(width: 5),
                                const Text('Cambiar usuario', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.accent)),
                              ]),
                            ),
                          ]),
                      ),
                    ]),
                  ),
                ]),

                // ── Apariencia ─────────────────────────────
                _SectionTitle(label: 'Apariencia', icon: isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined, muted: muted),
                _Card(card: card, border: border, children: [
                  _SettingsRow(
                    label: 'Modo oscuro',
                    sub: isDark ? 'Tema oscuro activo' : 'Tema claro activo',
                    border: border, textColor: textColor, muted: muted,
                    trailing: _Toggle(value: isDark, onChanged: () => context.read<AppProvider>().toggleTheme()),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
                    child: Row(children: [
                      Expanded(child: GestureDetector(
                        onTap: () { if (isDark) context.read<AppProvider>().toggleTheme(); },
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF8F3),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: !isDark ? AppColors.accent : border, width: !isDark ? 2 : 1),
                          ),
                          child: const Center(child: Text('Claro', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF1A1614)))),
                        ),
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: GestureDetector(
                        onTap: () { if (!isDark) context.read<AppProvider>().toggleTheme(); },
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1614),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: isDark ? AppColors.accent : border, width: isDark ? 2 : 1),
                          ),
                          child: const Center(child: Text('Oscuro', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFFFAF8F3)))),
                        ),
                      )),
                    ]),
                  ),
                ]),

                // ── Interés por cuota ─────────────────────
                _SectionTitle(label: 'Interés por cuota', icon: Icons.percent_rounded, muted: muted),
                _Card(card: card, border: border, children: [
                  _SettingsRow(
                    label: 'Interés por defecto',
                    sub: settings.defaultInterest.enabled
                      ? '${settings.defaultInterest.value}% aplicado automáticamente'
                      : 'Se pedirá al registrar cada préstamo',
                    border: border, textColor: textColor, muted: muted,
                    trailing: _Toggle(
                      value: settings.defaultInterest.enabled,
                      onChanged: () => context.read<AppProvider>().updateSettings(
                        settings.copyWith(defaultInterest: settings.defaultInterest.copyWith(enabled: !settings.defaultInterest.enabled))),
                    ),
                    last: !settings.defaultInterest.enabled,
                  ),
                  if (settings.defaultInterest.enabled)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Tasa por defecto', style: TextStyle(fontSize: 13, color: muted, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Row(children: [
                          SizedBox(
                            width: 80,
                            child: TextField(
                              controller: TextEditingController(text: settings.defaultInterest.value.toString()),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textColor),
                              decoration: InputDecoration(
                                filled: true, fillColor: bg,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: border, width: 1.5)),
                                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
                              ),
                              onChanged: (v) {
                                final val = double.tryParse(v) ?? settings.defaultInterest.value;
                                context.read<AppProvider>().updateSettings(
                                  settings.copyWith(defaultInterest: settings.defaultInterest.copyWith(value: val)));
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text('%', style: TextStyle(fontSize: 18, color: muted, fontWeight: FontWeight.w500)),
                        ]),
                        const SizedBox(height: 8),
                        Text('Se aplicará automáticamente a cada cuota al registrar un nuevo préstamo.',
                          style: TextStyle(fontSize: 12, color: muted, height: 1.5)),
                      ]),
                    ),
                ]),

                // ── Sesión ────────────────────────────────
                _SectionTitle(label: 'Sesión', icon: Icons.logout_rounded, muted: muted),
                _Card(card: card, border: border, children: [
                  if (!_logoutConfirm)
                    GestureDetector(
                      onTap: () => setState(() => _logoutConfirm = true),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(children: [
                          const Icon(Icons.logout_rounded, size: 18, color: AppColors.accent),
                          const SizedBox(width: 10),
                          const Text('Cerrar sesión', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.accent)),
                        ]),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('¿Seguro que deseas cerrar sesión?', style: TextStyle(fontSize: 14, color: textColor)),
                        const SizedBox(height: 12),
                        Row(children: [
                          ElevatedButton(
                            onPressed: () => context.read<AppProvider>().logout(),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                            child: const Text('Sí, salir', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => setState(() => _logoutConfirm = false),
                            style: OutlinedButton.styleFrom(foregroundColor: textColor, side: BorderSide(color: border),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            child: const Text('Cancelar', style: TextStyle(fontSize: 13)),
                          ),
                        ]),
                      ]),
                    ),
                ]),

                // App footer
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(children: [
                    ClipOval(child: Image.asset('assets/icon/Kitty_Prestamos_ICON.png', width: 32, height: 32, fit: BoxFit.contain)),
                    const SizedBox(height: 4),
                    Text('KittyPréstamos', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: muted)),
                    const SizedBox(height: 2),
                    Text('v1.0.0', style: TextStyle(fontSize: 11, color: muted)),
                  ]),
                ),
              ],
            ),
          ),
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
      width: 52, height: 52,
      decoration: const BoxDecoration(color: AppColors.dark, shape: BoxShape.circle),
      child: Center(child: Text(name.substring(0, 1).toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700))),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color muted;

  const _SectionTitle({required this.label, required this.icon, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 24, 0, 8),
      child: Row(children: [
        Icon(icon, size: 14, color: muted),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: muted, letterSpacing: 0.7)),
      ]),
    );
  }
}

class _Card extends StatelessWidget {
  final Color card;
  final Color border;
  final List<Widget> children;

  const _Card({required this.card, required this.border, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String label;
  final String sub;
  final Widget trailing;
  final Color border;
  final Color textColor;
  final Color muted;
  final bool last;

  const _SettingsRow({required this.label, required this.sub, required this.trailing,
    required this.border, required this.textColor, required this.muted, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: last ? Colors.transparent : border))),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textColor)),
          const SizedBox(height: 2),
          Text(sub, style: TextStyle(fontSize: 12, color: muted)),
        ])),
        const SizedBox(width: 12),
        trailing,
      ]),
    );
  }
}

class _Toggle extends StatelessWidget {
  final bool value;
  final VoidCallback onChanged;

  const _Toggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    return GestureDetector(
      onTap: onChanged,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 44, height: 25,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: value ? AppColors.accent : border,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(3),
            width: 19, height: 19,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 1))],
            ),
          ),
        ),
      ),
    );
  }
}

class _EditUserForm extends StatelessWidget {
  final TextEditingController ctrl;
  final String? error;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final Color bg;
  final Color border;
  final Color textColor;
  final Color muted;

  const _EditUserForm({required this.ctrl, this.error, required this.onSave,
    required this.onCancel, required this.bg, required this.border, required this.textColor, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(
        controller: ctrl,
        autofocus: true,
        style: TextStyle(fontSize: 14, color: textColor),
        decoration: InputDecoration(
          filled: true, fillColor: bg,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: border, width: 1.5)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
        ),
      ),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 4),
        child: Text(error!, style: const TextStyle(color: AppColors.accent, fontSize: 12))),
      const SizedBox(height: 8),
      Row(children: [
        ElevatedButton(onPressed: onSave,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.dark, foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
          child: const Text('Guardar', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: onCancel,
          style: OutlinedButton.styleFrom(foregroundColor: textColor, side: BorderSide(color: border),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          child: const Text('Cancelar', style: TextStyle(fontSize: 13))),
      ]),
    ]);
  }
}
