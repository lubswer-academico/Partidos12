# AGENTS.md — Guía de Arquitectura y Convenciones del Proyecto (`partidos14`)

Este archivo define las directrices técnicas, dependencias obligatorias y la arquitectura que todo agente o desarrollador debe seguir al trabajar en este repositorio.

---

## 1. Stack Tecnológico y Dependencias Principales

El proyecto se desarrolla en **Flutter** (Dart SDK `^3.13.4`) y utilizará de forma consistente las siguientes herramientas y mecanismos nativos:

- **Framework:** **Flutter** (Material Design).
- **Cliente HTTP:** **Dio** (`dio`) para todas las peticiones de red, configuración de `BaseOptions`, interceptores y manejo de errores HTTP.
  - *Regla:* No reemplazar `dio` por `http` u otros clientes externos salvo solicitud explícita.
- **Navegación:** **`Navigator.push`** (y `Navigator.pop`, `Navigator.pushReplacement`, etc.) como mecanismo de **navegación imperativa** nativo de Flutter mediante `MaterialPageRoute`.
  - *Regla:* No introducir paquetes de enrutamiento externo (como `go_router` o `auto_route`) a menos que se indique expresamente.
- **Manejo de Operaciones Asíncronas:** **`FutureBuilder`** como widget nativo de Flutter para gestionar el ciclo de vida de operaciones asíncronas en la capa de presentación.
  - *Regla:* Manejar explícitamente todos los estados del `AsyncSnapshot`: carga (`ConnectionState.waiting`), error (`snapshot.hasError`), datos vacíos y éxito (`snapshot.hasData`).
  - *Buena práctica:* Evitar invocar el `Future` directamente dentro del método `build()` si el widget puede reconstruirse con frecuencia; inicializarlo en `initState()` (en un `StatefulWidget`) o mediante un método de recarga controlado.

---

## 2. Fuente de Datos Externa: API-Football

La aplicación consumirá **API-Football** (v3) como proveedor de datos deportivos a través de **Dio**, ya que ofrece cobertura estructurada de partidos, ligas, países/regiones y estadísticas detalladas.

### Capacidades y Consultas Principales
- **Regiones, países y ligas disponibles:** Permite consultar y listar las regiones/países, competiciones y partidos sobre los cuales la API gestiona información.
- **Partidos por fecha:** Consulta de partidos programados o disputados filtrados por fecha (por ejemplo, `/fixtures?date=YYYY-MM-DD`).
- **Detalle de partido por ID:** Consulta de información detallada de un partido específico mediante su identificador único (por ejemplo, `/fixtures?id=<fixture_id>`).

### Autenticación y Configuración en Dio
- **Autenticación por header:** Todas las peticiones deben enviar la API Key en un encabezado HTTP (por ejemplo, `x-apisports-key: <API_KEY>`).
- **Centralización:** La `baseUrl` y el header de autenticación deben configurarse de forma centralizada en `lib/shared/network/` mediante `BaseOptions` o un `Interceptor` de **Dio**, evitando repetir headers manualmente en cada servicio.
- **Seguridad de credenciales:** No hardcodear la API Key directamente en el código fuente versionado; inyectarla preferiblemente mediante variables de entorno (`--dart-define`) o un archivo de configuración excluido del control de versiones.

---

## 3. Arquitectura: Clean Architecture + Vertical Slicing

El proyecto se organiza siguiendo **Clean Architecture** (enfoque DDD / Hexagonal), separando sus acciones de negocio mediante **Vertical Slicing** agrupado por **features**.

Cada feature encapsula de forma independiente sus propias capas (`application`, `domain`, `infrastructure`, `presentation`), reduciendo el acoplamiento entre módulos y facilitando la escalabilidad.

### Estructura de Directorios

```text
lib/
├── app/
│   ├── di/                # Cableado simple de dependencias
│   └── theme/             # Estilos y tema global de la app
│
├── shared/
│   ├── constants/         # Constantes transversales y configuración de endpoints
│   ├── errors/            # Excepciones y Failures compartidos
│   ├── network/           # Configuración centralizada del cliente Dio e interceptores
│   ├── utils/             # Utilidades compartidas (ej. formateadores de fecha)
│   └── widgets/           # Componentes de UI reutilizables entre features
│
├── features/
│   └── <nombre_feature>/  # Vertical slice por funcionalidad / acción de negocio
│       ├── application/       # Casos de uso / acciones de negocio concretas
│       ├── domain/
│       │   ├── entities/      # Entidades puras de negocio (sin dependencias de Flutter/Dio)
│       │   ├── repositories/  # Contratos / interfaces abstractas
│       │   └── services/      # (Opcional) Servicios de dominio con lógica pura entre entidades
│       ├── infrastructure/
│       │   ├── models/        # DTOs / modelos con fromJson y mapeo a entidades
│       │   ├── services/      # Consumo de APIs usando Dio (API-Football)
│       │   └── repositories/  # Implementaciones concretas de los contratos de domain
│       └── presentation/
│           ├── pages/         # Pantallas (navegación con Navigator.push, carga con FutureBuilder)
│           └── widgets/       # Componentes de UI propios del feature
│
└── main.dart
```

### Reglas de Dependencia entre Capas

1. **`domain` (Capa de Dominio):**
   - Es el núcleo de cada feature.
   - **No debe importar** Flutter (`package:flutter/...`), `dio` ni clases de `application`, `infrastructure` o `presentation`.
   - Define entidades, contratos de repositorios y (solo cuando aplique) servicios de dominio puros.
2. **`application` (Capa de Aplicación):**
   - Depende únicamente de `domain`.
   - Contiene los casos de uso (*use cases*) que orquestan cada acción de negocio.
3. **`infrastructure` (Capa de Infraestructura):**
   - Depende de `domain` y de `shared` (por ejemplo, la instancia de `Dio`).
   - Implementa los repositorios definidos en `domain`, consume API-Football desde `services/` y transforma respuestas JSON (`models/`) en `entities`.
4. **`presentation` (Capa de Presentación):**
   - Depende de `application` (casos de uso) y `domain/entities`.
   - Construye la UI con Flutter, consume operaciones asíncronas mediante `FutureBuilder` y gestiona transiciones entre pantallas con `Navigator.push`.
   - **No debe realizar** llamadas HTTP con `Dio` directamente desde los widgets.

---

## 4. Reglas para Agentes y Desarrollo

- **Respetar el Vertical Slicing:** Toda nueva funcionalidad o acción de negocio debe crearse dentro de `lib/features/<feature>/` con sus respectivas capas (`application`, `domain`, `infrastructure`, `presentation`), evitando archivos monolíticos o mezclar lógica de distintos features.
- **No agregar dependencias innecesarias:** Ceñirse a Flutter nativo (`Navigator.push`, `FutureBuilder`) y `dio`, salvo que el usuario autorice nuevos paquetes en `pubspec.yaml`.
- **Centralizar `Dio`:** Configurar una única instancia o fábrica de `Dio` en `lib/shared/network/` e inyectarla en los servicios de infraestructura.
- **Verificación:** Después de realizar cambios de código, ejecutar `flutter analyze` (y `flutter test` si existen pruebas) para asegurar que no haya errores de análisis estático ni regresiones.
