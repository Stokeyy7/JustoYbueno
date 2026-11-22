# Guía de Sustentación Individual y Documentación Técnica de POO
**Asignatura:** Lenguajes de Programación II  
**Facilitador:** Mgter. Pablo Fuller | **Grupo:** 1SF121  
**Proyecto:** Sistema Web de Gestión de Inventario y Punto de Venta (`JavaSysWeb`)  

---

## 1. Mapa de Aplicación de Conceptos de POO (Para la Sustentación)

Cada estudiante del equipo debe dominar y saber señalar en el código fuente las siguientes evidencias obligatorias solicitadas en la rúbrica de evaluación:

### A. Herencia (Superclases, Subclases y `super`)
- **Superclase abstracta:** `com.sysventas.javasysweb_.model.Persona`
  - Define los atributos comunes protegidos (`protected int id`, `protected String nombreCompleto`, `protected boolean activo`).
- **Subclases:**
  - `com.sysventas.javasysweb_.model.Usuario extends Persona`: añade `idRol`, `nombreRol`, `nombreUsuario`, `resetearClave`.
  - `com.sysventas.javasysweb_.model.Cliente extends Persona`: añade `tipoDocumento`, `numeroDocumento`, `telefono`, `email`, `direccion`.
- **Uso de `super`:**
  - En los constructores de `Usuario` y `Cliente`, se invoca al constructor de la superclase mediante `super(id, nombreCompleto, activo)`.
  - Esto garantiza la inicialización adecuada del estado heredado y evita redundancia de código.

### B. Modificadores de Acceso
- `private`: Atributos específicos encapsulados en cada clase (ej. `private String clave`, `private String numeroDocumento`).
- `protected`: Atributos en la superclase `Persona` (`id`, `nombreCompleto`, `activo`), accesibles directamente por sus subclases `Usuario` y `Cliente`.
- `public`: Métodos de interfaz, getters/setters y constructores accesibles desde controladores y vistas.
- *Package-private (defecto)*: Métodos y clases dentro de sus paquetes correspondientes.

### C. Sobrecarga y Sobrescritura (`@Override`)
- **Sobrecarga (Compile-time Polymorphism):**
  - Múltiples constructores en `Persona`, `Usuario`, `Cliente`, `UnidadMedida`, `Categoria`, `Producto` (constructores por defecto vs constructores parametrizados).
- **Sobrescritura (Runtime Polymorphism):**
  - El método abstracto `getIdentificadorPrincipal()` declarado en `Persona` es sobrescrito con `@Override` de forma polimórfica en:
    - `Usuario`: Retorna formato de usuario y rol.
    - `Cliente`: Retorna nombre del cliente y su documento de identidad (Cédula/RUC).
  - Sobrescritura de `toString()` en los modelos.
  - Sobrescritura de métodos del ciclo de vida de Jakarta Servlets (`doGet`, `doPost`).

### D. Clases Abstractas e Interfaces
- **Clase Abstracta:** `Persona`
  - No puede instanciarse directamente (`new Persona()` daría error de compilación). Modela la abstracción de una persona física o jurídica en el negocio.
- **Interfaz Genérica:** `com.sysventas.javasysweb_.dao.ICRUD<T>`
  - Contrato que define `listar()`, `obtenerPorId(id)`, `insertar(entidad)`, `actualizar(entidad)`, `cambiarEstado(id)`.
  - Implementada por `UnidadMedidaDAO`, `CategoriaDAO`, `ProductoDAO` y `ClienteDAO`.

### E. Colecciones (`Collection`, `List`, `ArrayList`, `LinkedList`)
- **`List` y `ArrayList`:**
  - Utilizado en todos los DAOs para el retorno y manejo de registros desde la base de datos (ej. `List<Producto> lista = new ArrayList<>();`).
- **`LinkedList` y `Collection`:**
  - Implementado en `com.sysventas.javasysweb_.model.HistorialOperaciones`:
    - Gestiona el historial en memoria de acciones recientes por sesión.
    - Operaciones demostradas:
      - `addFirst()` / `add()`: Inserción eficiente en la cabeza de la lista.
      - `removeLast()` / `remove()`: Eliminación al superar la capacidad máxima (FIFO).
      - `get(int index)`: Acceso por índice.
    - Recorrido con ciclo `for` tradicional: método `contarAccionesConPalabra()`.
    - Recorrido con ciclo mejorado `foreach` sobre la interfaz `Collection`: método `formatearHistorialComoTexto()`.

---

## 2. Arquitectura del Sistema (MVC + Procedimientos Almacenados)

```
[ Navegador Web ]
       │ (HTTP GET/POST)
       ▼
[ Controladores / Servlets (Jakarta EE 10) ]
  • LoginServlet (/login)
  • LogoutServlet (/cerrarSesion)
  • InicioServlet (/inicio)
  • CambioClaveServlet (/cambiarClave)
  • UnidadMedidaServlet (/unidades)
  • CategoriaServlet (/categorias)
  • ProductoServlet (/productos)
  • ClienteServlet (/clientes)
       │
       ├──► [ Vistas (JSP + CSS) ] en WEB-INF/vistas/
       │
       ▼
[ Capa de Acceso a Datos (DAOs) ]
  • AutenticacionDAO
  • UnidadMedidaDAO (implements ICRUD<UnidadMedida>)
  • CategoriaDAO (implements ICRUD<Categoria>)
  • ProductoDAO (implements ICRUD<Producto>)
  • ClienteDAO (implements ICRUD<Cliente>)
       │ (JDBC + CallableStatement)
       ▼
[ Base de Datos: Microsoft SQL Server (JavaVentasDB) ]
  • Procedimientos Almacenados (sp_loginUsuario, sp_listar..., sp_insertar..., etc.)
  • Tablas: Rol, Usuario, UnidadMedida, Categoria, Producto, Cliente
```

---

## 3. Preguntas Frecuentes del Facilitador (Simulacro de Sustentación)

1. **¿Por qué la clase `Persona` es abstracta?**  
   *Respuesta:* Porque representa una entidad conceptual genérica. En nuestro sistema no existen personas "genéricas", sino usuarios con credenciales y roles del sistema, o clientes comerciales. Al ser abstracta, obligamos a especializar el comportamiento y reutilizar atributos comunes mediante herencia.

2. **¿Dónde se utiliza la palabra reservada `super`?**  
   *Respuesta:* En los constructores de `Usuario` y `Cliente` para invocar al constructor de `Persona` (`super(id, nombreCompleto, activo)`), pasando los atributos compartidos a la clase base.

3. **¿Cuál es la diferencia entre un `ArrayList` y una `LinkedList` en el proyecto?**  
   *Respuesta:* El `ArrayList` lo utilizamos en los listados de los DAOs porque se basa en un arreglo dinámico con acceso rápido por índice `O(1)`. La `LinkedList` la utilizamos en `HistorialOperaciones` porque maneja nodos doblemente enlazados, haciendo que insertar al inicio (`addFirst`) y remover al final (`removeLast`) sea `O(1)` sin necesidad de redimensionar memoria.

4. **¿Por qué se usan Procedimientos Almacenados en lugar de SQL directo?**  
   *Respuesta:* Centraliza la lógica de consultas en el motor de base de datos, mejora el rendimiento de ejecución al compilarse en SQL Server, previene inyecciones SQL y desacopla la estructura de las tablas del código Java.

5. **¿Cómo se asegura que las contraseñas no viajen ni se guarden en texto plano?**  
   *Respuesta:* Se emplea el algoritmo BCrypt (`org.mindrot.jbcrypt.BCrypt`). Se genera un salt aleatorio con costo 12 (`BCrypt.gensalt(12)`), y en el login se valida mediante `BCrypt.checkpw(claveIngresada, hashAlmacenado)` sin descifrar el hash.
