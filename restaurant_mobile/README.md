# BistroPOS — Sistema de Gestión de Restaurantes

Aplicación móvil desarrollada en **Flutter** para la operación integral de un restaurante en tiempo real. Permite administrar la disponibilidad de mesas, consultar el catálogo de platillos, levantar y cobrar comandas, y gestionar el personal del establecimiento mediante control de acceso basado en roles (`ADMIN` y `MESERO`), conectándose a una API REST desarrollada en **Java Spring Boot** desplegada en la nube.

---

## Características Principales

* **Autenticación y Seguridad JWT:** Inicio de sesión con persistencia de sesión local (`SharedPreferences`), encriptación de contraseñas con BCrypt en servidor y validación mediante tokens *Bearer JWT*.
* **Control de Acceso por Roles (`ADMIN` / `MESERO`):**
  * **Mesero:** Acceso a las vistas de **Salón**, **Menú** y **Comandas**.
  * **Administrador:** Acceso completo, incluyendo la pestaña exclusiva **Equipo** para dar de alta, editar roles/datos y eliminar integrantes del personal (con protección contra autoeliminación y validación de integridad referencial).
* **Gestión de Salón (`/tables`):** Visualización y administración del estado de las mesas del restaurante.
* **Catálogo de Menú (`/dishes`):** Consulta y administración de platillos disponibles con selección directa hacia la comanda activa.
* **Comandas y Cobro (`/orders`):** Carrito interactivo para armar órdenes asignadas a mesa y mesero, seguimiento de estados y registro de método de pago.
* **Interfaz Adaptativa (Material 3):** Soporte nativo para **Modo Claro** y **Modo Oscuro** con sincronización manual y pull-to-refresh.

---

## Arquitectura y Stack Tecnológico

| Capa | Tecnología | Descripción |
| :--- | :--- | :--- |
| **Frontend Móvil** | Flutter / Dart (Material 3) | Cliente Android multiplataforma con arquitectura reactiva basada en `Provider`. |
| **Backend API** | Java 25 + Spring Boot 4 | API RESTful documentada con OpenAPI / Swagger UI y asegurada con Spring Security + JWT. |
| **Base de Datos** | PostgreSQL (Neon Cloud) | Persistencia relacional administrada en la nube con Spring Data JPA / Hibernate. |
| **Despliegue Cloud** | Docker + Render | Contenedor multi-etapa (`eclipse-temurin:25-jre`) desplegado con HTTPS automático. |

---

## Estructura del Proyecto (`lib/`)

```text
lib/
├── core/
│   └── api_constants.dart        # URL base del servidor en la nube y rutas de endpoints
├── models/
│   ├── dining_table.dart         # Modelo de mesa
│   ├── dish.dart                 # Modelo de platillo
│   ├── order.dart                # Modelo de comanda y detalle de orden
│   └── staff_user.dart           # Modelo de empleado y rol
├── providers/
│   ├── auth_provider.dart        # Estado de sesión, token JWT y validación de rol ADMIN
│   ├── restaurant_provider.dart  # Estado global de mesas, menú, comandas, carrito y equipo
│   └── theme_provider.dart       # Control de tema claro / oscuro
├── screens/
│   ├── dishes_screen.dart        # Gestión y selección de platillos
│   ├── home_screen.dart          # Navegación principal condicional por rol
│   ├── login_screen.dart         # Pantalla de inicio de sesión
│   ├── orders_screen.dart        # Creación, seguimiento y cobro de comandas
│   ├── register_screen.dart      # Registro de nuevos integrantes
│   ├── tables_screen.dart        # Control de mesas del salón
│   └── users_screen.dart         # CRUD de personal (exclusivo para ADMIN)
├── services/
│   └── api_service.dart          # Cliente HTTP con inyección de Bearer Token y manejo de errores
└── main.dart                     # Punto de entrada e inyección de MultiProvider
```

---

## Endpoints Principales Consumidos

| Módulo | Método | Endpoint | Acceso | Descripción |
| :--- | :--- | :--- | :--- | :--- |
| **Auth** | `POST` | `/auth/login` | Público | Autentica credenciales y devuelve `jwt`, `id`, `rol` y `nombre`. |
| **Auth** | `POST` | `/auth/register` | Público | Registra un nuevo empleado con contraseña encriptada. |
| **Usuarios** | `GET` | `/auth/users` | Autenticado | Lista el personal registrado. |
| **Usuarios** | `PUT` / `DELETE` | `/auth/users/{id}` | Solo `ADMIN` | Actualiza datos/rol o elimina un usuario del sistema. |
| **Mesas** | `GET` / `POST` / `PUT` / `DELETE` | `/tables` | Autenticado | Operaciones CRUD sobre las mesas del salón. |
| **Platillos** | `GET` / `POST` / `PUT` / `DELETE` | `/dishes` | Autenticado | Operaciones CRUD sobre el menú del restaurante. |
| **Comandas** | `GET` / `POST` / `PUT` / `DELETE` | `/orders` | Autenticado | Creación de órdenes, actualización de estado y cobro. |

---

## Instalación y Ejecución

### Prerrequisitos
* Flutter SDK (`>= 3.x`) y Dart SDK instalados.
* Dispositivo físico Android con depuración USB activada o emulador Android.

### Pasos de configuración
1. **Clonar el repositorio:**
   ```bash
   git clone [https://github.com/Perean561/restaurant_mobile.git](https://github.com/Perean561/restaurant_mobile.git)
   cd restaurant_mobile
   ```

2. **Verificar la URL del backend:**
   En `lib/core/api_constants.dart`, confirma que `baseUrl` apunte al servicio desplegado en Render:
   ```dart
   static const String baseUrl = '[https://tu-servicio.onrender.com](https://tu-servicio.onrender.com)';
   ```

3. **Instalar dependencias:**
   ```bash
   flutter pub get
   ```

4. **Ejecutar la aplicación:**
   ```bash
   flutter run --release
   ```

---

## Credenciales de Acceso Inicial

El backend inicializa automáticamente un usuario administrador al desplegarse por primera vez:

* **Usuario / Correo:** `admin@restaurante.com`
* **Contraseña:** `123456`
* **Rol:** `ADMIN`

*(Nota: Al utilizar el plan gratuito de Render, el servidor entra en suspensión tras 15 minutos de inactividad y tarda entre 30 y 50 segundos en responder a la primera petición).*

---

## Autor

**Brian Aldair Perez Nahuat**  
Ingeniería en Sistemas Computacionales — Instituto Tecnológico de Mérida (TecNM)