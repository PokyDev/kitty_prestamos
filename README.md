<p align="center">
  <img src="assets/icon/Kitty_Prestamos_ICON.png" alt="Kitty Préstamos Logo" width="150"/>
</p>

<h1 align="center">Kitty Préstamos</h1>

<p align="center">
  Aplicación móvil para gestión de préstamos personales — control total de clientes, cuotas y ganancias.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.38-blue?logo=flutter" alt="Flutter"/>
  <img src="https://img.shields.io/badge/Dart-3.10-blue?logo=dart" alt="Dart"/>
  <img src="https://img.shields.io/badge/Supabase-Backend-green?logo=supabase" alt="Supabase"/>
  <img src="https://img.shields.io/badge/Estado-En%20desarrollo-orange" alt="Estado"/>
</p>

---

## ¿Qué es Kitty Préstamos?

**Kitty Préstamos** es una aplicación móvil diseñada para personas que realizan préstamos informales o personales. Permite llevar un registro claro y organizado de cada préstamo: a quién se le prestó, cuánto, a qué tasa de interés, el estado de cada cuota y las ganancias generadas.

---

## Funcionalidades principales

| Módulo | Descripción |
|---|---|
| **Clientes** | Registro de personas a las que se les ha prestado dinero |
| **Préstamos** | Creación de préstamos con monto, interés y plazo personalizados |
| **Cuotas** | Seguimiento de cuotas con estados: `pagada`, `pendiente`, `atrasada` |
| **Dashboard** | Vista general del saldo disponible, capital prestado y ganancias |
| **Intereses** | Configuración de tasa de interés por préstamo individual |
| **Historial** | Registro completo de movimientos por cliente |

---

## Roadmap de desarrollo

### Fase 1 — Configuración inicial ✅
- [x] Proyecto Flutter inicializado
- [x] Estructura de carpetas y assets definida
- [x] Repositorio GitHub creado y sincronizado

### Fase 2 — Diseño UI
- [ ] Consumo de plantilla diseñada en Claude Design
- [ ] Implementación de componentes visuales base

### Fase 3 — Desarrollo funcional
- [ ] Integración con Supabase (autenticación y base de datos)
- [ ] CRUD completo de clientes y préstamos
- [ ] Lógica de cuotas, intereses y cálculos financieros

### Fase 4 — Experiencia de usuario y lanzamiento
- [ ] Splash screens personalizadas
- [ ] Diseño propio refinado
- [ ] Publicación en tiendas (Play Store / App Store)

---

## Tecnologías

- **Flutter** — Framework de desarrollo móvil multiplataforma
- **Dart** — Lenguaje de programación
- **Supabase** — Backend as a Service (base de datos, autenticación, tiempo real)

---

## Estructura del proyecto

```
kitty_prestamos/
├── assets/
│   ├── icon/          # Ícono e imágenes de marca
│   └── images/        # Imágenes de la aplicación
├── lib/
│   └── main.dart      # Punto de entrada
├── pubspec.yaml
└── README.md
```

---

## Instalación y ejecución local

```bash
# Clonar el repositorio
git clone https://github.com/PokyDev/kitty_prestamos.git
cd kitty_prestamos

# Instalar dependencias
flutter pub get

# Ejecutar en modo debug
flutter run
```

---

<p align="center">Desarrollado con Flutter — 2026</p>
