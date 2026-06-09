# App de Gestión de Gastos Personales

## Descripción General

Aplicación desarrollada en Flutter enfocada en el control y análisis de gastos personales.

La aplicación permitirá:

- Registrar gastos manualmente
- Clasificar gastos por categorías
- Diferenciar gastos fijos y variables
- Generar reportes mensuales
- Analizar frecuencia de compras
- Sincronizar información en la nube mediante Firebase
- Funcionar como PWA instalable en iPhone y otros dispositivos

---

# Objetivo del MVP

Construir una aplicación simple, rápida y escalable que permita:

- Llevar control de gastos diarios
- Visualizar reportes mensuales
- Identificar hábitos de consumo
- Tener sincronización multi-dispositivo
- Instalarse en iPhone sin App Store

---

# Stack Tecnológico

## Frontend

- Flutter
- Flutter Web
- PWA
- Riverpod (gestión de estado)

---

## Backend

Firebase:

- Firebase Authentication
- Cloud Firestore
- Firebase Hosting
- Firebase Analytics (futuro)
- Firebase Cloud Functions (futuro)

---

# Arquitectura General

```text
Cliente (iPhone / Web / Android)
            │
            ▼
      Flutter Web PWA
            │
            ▼
         Firebase
   ├── Authentication
   ├── Firestore
   ├── Hosting
   └── Cloud Functions (futuro)
```

---

# Funcionalidades del MVP

## 1. Autenticación

### Requerimientos

- Login con Google
- Login con email y contraseña
- Mantener sesión iniciada
- Logout

---

## 2. Gestión de Categorías

### Categorías iniciales

- Carne
- Huevos
- Internet
- Arriendo
- Gimnasio

---

### Tipo de categorías

```text
fixed
variable
```

---

### Funcionalidades

- Crear categoría
- Editar categoría
- Eliminar categoría
- Filtrar por tipo

---

## 3. Registro de Gastos

### Campos

```json
{
  "id": "uuid",
  "categoryId": "uuid",
  "amount": 50000,
  "date": "2026-05-06",
  "notes": "Compra de carne"
}
```

---

### Funcionalidades

- Crear gasto
- Editar gasto
- Eliminar gasto
- Filtrar por mes
- Filtrar por categoría
- Ordenar por fecha

---

## 4. Dashboard Principal

### Mostrar

- Total gastado del mes
- Gasto por categoría
- Últimos gastos
- Categoría con mayor gasto
- Cantidad de transacciones

---

## 5. Reportes Mensuales

### Métricas

- Total mensual
- Promedio diario
- Gastos fijos
- Gastos variables
- Distribución por categoría

---

## 6. Frecuencia de Compras

### Objetivo

Calcular cada cuántos días se realiza una compra repetitiva.

Ejemplo:

```text
Carne:
01 mayo
05 mayo
10 mayo
15 mayo

Promedio:
4.6 días
```

---

# Funcionalidades Futuras

## Fase 2

- Gráficas
- Presupuestos
- Alertas
- Exportar CSV
- Exportar PDF
- Backup manual

---

## Fase 3

- IA para análisis de gastos
- Predicción de consumo
- Recomendaciones automáticas
- Detección de anomalías

---

# Estructura del Proyecto Flutter

```text
/lib
  /core
    /constants
    /theme
    /utils

  /models
    transaction_model.dart
    category_model.dart
    user_model.dart

  /services
    firebase_service.dart
    auth_service.dart
    firestore_service.dart

  /repositories
    transaction_repository.dart
    category_repository.dart

  /providers
    auth_provider.dart
    transaction_provider.dart
    category_provider.dart

  /screens
    /auth
    /dashboard
    /transactions
    /categories
    /reports
    /settings

  /widgets

  main.dart
```

---

# Firestore Database Structure

# Collection: users

```text
users/{userId}
```

Ejemplo:

```json
{
  "name": "Roni",
  "email": "roni@email.com",
  "createdAt": "timestamp"
}
```

---

# Subcollection: categories

```text
users/{userId}/categories/{categoryId}
```

Ejemplo:

```json
{
  "name": "Carne",
  "type": "variable",
  "createdAt": "timestamp"
}
```

---

# Subcollection: transactions

```text
users/{userId}/transactions/{transactionId}
```

Ejemplo:

```json
{
  "categoryId": "categoryId",
  "amount": 50000,
  "date": "timestamp",
  "notes": "Compra semanal"
}
```

---

# Seguridad Firestore

## Reglas básicas

Cada usuario solo puede acceder a sus propios datos.

Ejemplo:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;

      match /{document=**} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

# Diseño UI/UX

## Material Design

La aplicación debe utilizar exclusivamente Material 3 (Material You).

### Requerimientos

- Usar MaterialApp con Material 3 habilitado
- Utilizar componentes oficiales Material 3
- Diseño limpio y minimalista
- Soporte responsive para móvil y web
- Espaciados consistentes
- Uso de cards modernas
- Bottom navigation moderna
- Dialogs Material 3
- Inputs modernos con buen padding
- Dark mode preparado para futuro

### Configuración requerida

```dart
MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
  ),
)
```

---

# UI/UX Guidelines

## Objetivos

- Registro rápido de gastos
- Interfaz minimalista
- Pocas pulsaciones
- Fácil lectura de reportes
- Optimizada para móvil

---

# PWA Requirements

La aplicación debe:

- Ser instalable en iPhone
- Funcionar desde navegador
- Tener ícono propio
- Mantener sesión iniciada
- Ser responsive

---

# Estado Global

Usar Riverpod.

Evitar:

- Provider clásico
- lógica mezclada en widgets
- consultas Firebase dentro de widgets

---

# Repositorios

Implementar patrón Repository.

Ejemplo:

```text
UI
 ↓
Provider
 ↓
Repository
 ↓
Firebase Service
```

---

# Estrategia de Desarrollo

## Fase 1

Implementar:

- Login
- CRUD categorías
- CRUD gastos
- Dashboard
- Reportes básicos

---

## Fase 2

Implementar:

- PWA completa
- Gráficas
- Exportaciones
- Presupuestos

---

## Fase 3

Implementar:

- IA
- Predicciones
- Recomendaciones inteligentes

---

# Dependencias Recomendadas

```yaml
firebase_core
firebase_auth
cloud_firestore
firebase_analytics
flutter_riverpod
go_router
intl
fl_chart
uuid
```

---

# Requerimientos Técnicos

## Flutter

Versión recomendada:

```text
Flutter 3.22+
```

---

## Firebase

Configurar:

- Authentication
- Firestore
- Hosting

---

# Deploy

## Desarrollo

```bash
flutter run -d chrome
```

---

## Build Web

```bash
flutter build web
```

---

## Deploy Firebase

```bash
firebase deploy
```

---

# Consideraciones Importantes

## No usar backend propio inicialmente

Evitar:

- Laravel
- VPS
- Docker
- MySQL
- APIs complejas

Firebase cubre completamente el MVP.

---

# Escalabilidad

La arquitectura debe permitir:

- Migrar parcialmente a backend propio
- Agregar IA
- Integrar analytics
- Agregar suscripciones

---

# Objetivo Final

Construir una aplicación rápida, simple y útil enfocada en generar hábito de control financiero diario.

La prioridad es:

1. UX simple
2. Registro rápido
3. Reportes claros
4. Sincronización automática
5. Escalabilidad

