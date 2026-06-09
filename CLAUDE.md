# CLAUDE.md — Gastly

App de gestión de gastos personales. Flutter Web PWA + Firebase.

---

## Stack

- Flutter 3.22+ / Dart 3.x
- Flutter Riverpod (estado)
- go_router (navegación)
- Firebase Auth + Cloud Firestore + Firebase Hosting
- intl, uuid
- Material 3 (useMaterial3: true)

---

## Arquitectura obligatoria

```
UI (screens/widgets)
  ↓ watch/read
Providers (Riverpod)
  ↓
Repositories
  ↓
Services (Firebase)
  ↓
Firebase (Auth / Firestore)
```

Nunca acceder a Firebase directamente desde un widget o screen.
Nunca poner lógica de negocio dentro de un widget.
Toda consulta Firestore va en `FirestoreService`, no en repositorios ni providers.

---

## Estructura de directorios

```
lib/
  core/constants/   app_constants.dart
  core/theme/       app_theme.dart
  core/utils/       app_date_utils.dart
  models/           category_model.dart · transaction_model.dart · user_model.dart
  services/         auth_service.dart · firestore_service.dart · seed_service.dart
  repositories/     category_repository.dart · transaction_repository.dart
  providers/        auth_provider.dart · category_provider.dart · transaction_provider.dart
  screens/          auth/ · dashboard/ · transactions/ · categories/ · reports/ · settings/
  widgets/          app_shell.dart · expense_card.dart · summary_card.dart · category_chip.dart
  router.dart
  main.dart
  firebase_options.dart
```

Respetar esta estructura. No crear carpetas fuera de ella sin justificación.

---

## Firestore — estructura de datos

```
users/{userId}
  name, email, createdAt

users/{userId}/categories/{categoryId}
  name: String
  type: "fixed" | "variable"
  createdAt: Timestamp

users/{userId}/transactions/{transactionId}
  categoryId: String
  amount: number
  date: Timestamp
  notes: String
```

Cada usuario solo puede leer/escribir sus propios datos (ver firestore.rules).

---

## Reglas de código

### Modelos
- Inmutables: todos los campos `final`.
- Siempre implementar `fromFirestore()`, `toFirestore()` y `copyWith()`.
- `CategoryType` es un enum: `fixed` / `variable`. No usar Strings sueltos.

### Providers
- Usar `StreamProvider.family<T, String>` donde el parámetro es el UID.
- `selectedMonthProvider` es el único estado global de UI permitido.
- No crear providers sin pasar por repository.

### Servicios
- `FirestoreService` es el único punto de acceso a Firestore.
- `AuthService` es el único punto de acceso a Firebase Auth.
- `SeedService` solo se llama una vez por usuario (revisa si ya existen datos).

### UI
- Material 3 en todo. No usar componentes deprecated de Material 2.
- `useMaterial3: true` siempre activo en el tema.
- Bottom navigation con `NavigationBar` (no `BottomNavigationBar`).
- Formularios con `OutlineInputBorder`, `FilledButton`, `SegmentedButton`.
- Responsive: la app debe verse bien en móvil y web.
- No mezclar lógica en `build()`. Si un método crece, extraerlo a widget o helper.

### Navegación
- Toda navegación usa `context.go()` de go_router.
- No usar `Navigator.push` directamente.
- El router redirige automáticamente según estado de auth.

---

## Categorías por defecto

Al registrarse un nuevo usuario se crean automáticamente:

| Categoría | Tipo     |
|-----------|----------|
| Arriendo  | fixed    |
| Internet  | fixed    |
| Gimnasio  | fixed    |
| Carne     | variable |
| Huevos    | variable |

Esto lo maneja `SeedService.seedDefaultCategoriesIfEmpty()`.

---

## Internacionalización

- Fechas en español usando `intl` con locale `'es'`.
- Moneda: formato colombiano (`\$` sin decimales). Usar `AppDateUtils.formatCurrency()`.
- Siempre llamar `initializeDateFormatting('es', null)` en `main()` antes de `runApp`.

---

## PWA

- `web/manifest.json` configurado para ser instalable en iPhone.
- `display: standalone`, icons maskable incluidos.
- No modificar `web/index.html` sin revisar compatibilidad iOS.

---

## Firebase

- Credenciales en `lib/firebase_options.dart` (generado por `flutterfire configure`).
- No commitear credenciales reales. `firebase_options.dart` está en `.gitignore` si el repo es público.
- Reglas Firestore en `firestore.rules`. Desplegar con `firebase deploy --only firestore:rules`.
- Deploy web: `flutter build web && firebase deploy`.

---

## Fases del proyecto

### Fase 1 — MVP (actual)
Login · CRUD categorías · CRUD gastos · Dashboard · Reportes básicos · Frecuencia de compras

### Fase 2 — Pendiente
Gráficas (fl_chart) · Presupuestos · Alertas · Exportar CSV/PDF · PWA completa

### Fase 3 — Futuro
IA para análisis · Predicción de consumo · Recomendaciones · Detección de anomalías

No implementar funcionalidades de fase 2 o 3 sin que el usuario lo solicite explícitamente.

---

## Lo que NO hacer

- No usar Provider clásico (solo Riverpod).
- No usar `BottomNavigationBar` (usar `NavigationBar` de Material 3).
- No poner consultas Firebase dentro de widgets.
- No usar backend propio (Laravel, VPS, Docker, MySQL). Firebase cubre el MVP.
- No implementar fl_chart ni gráficas hasta que se solicite (Fase 2).
- No agregar dependencias sin revisar compatibilidad con Flutter 3.22+.
- No crear archivos fuera de la estructura definida sin justificación.
