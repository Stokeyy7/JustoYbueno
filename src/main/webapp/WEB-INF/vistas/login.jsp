<%-- Formulario de inicio de sesión --%>
<%-- Configura la codificación de la página JSP. --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!-- Indica que el idioma de la página es español. -->
<!DOCTYPE html>
<html lang="es">
<head>
 <!-- Permite mostrar correctamente tildes y caracteres especiales. -->
 <meta charset="UTF-8">
 <!-- Adapta la página a celulares y computadoras. -->
 <meta name="viewport" content="width=device-width, initial-scale=1.0">
 <!-- Define el título de la pestaña del navegador. -->
 <title>JavaSysWeb - Iniciar sesión</title>
 <!-- Carga la tipografía Montserrat. -->
 <link rel="preconnect" href="https://fonts.googleapis.com">
 <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
 <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap"
 rel="stylesheet">
 <!-- Permite utilizar íconos de Font Awesome. -->
 <link rel="stylesheet"
 href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
 <!-- Conecta esta página con los estilos del proyecto. -->
 <link rel="stylesheet"
 href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
 <!-- Área principal que contiene la tarjeta del formulario. -->
 <main>
 <!-- Tarjeta que agrupa el encabezado y el formulario de inicio de sesión. -->
 <section class="formulario">
 <!-- Encabezado con el logotipo y nombre del sistema. -->
 <header class="encabezado">
 <div class="marca">
 <!-- Ícono principal del carrito de compras. -->
 <i class="fa-solid fa-cart-shopping icono-carrito"
 aria-hidden="true"></i>
 <!-- Nombre y descripción del sistema. -->
 <div class="marca-texto">
 <h1>
 <span class="nombre-azul">Java</span><span class="nombre-oscuro">SysWeb</span>
 </h1>
<p>Sistema de Gestión de Inventario</p>
 </div>
 </div>
 </header>
 <!-- Muestra un mensaje cuando las credenciales son incorrectas
 o cuando ocurre un problema durante la autenticación. -->
 <% if (request.getAttribute("error") != null) { %>
 <div class="mensaje-error">
 <i class="fa-solid fa-circle-exclamation"
 aria-hidden="true"></i>
 <%= request.getAttribute("error") %>
 </div>
 <% } %>
 <!-- Envía las credenciales al servlet LoginServlet1 mediante POST. De esta manera,
 el formulario enviará las credenciales al servlet que realmente tiene configurado
 el método doPost() que acabas de compartir. -->
 <form action="${pageContext.request.contextPath}/login1" method="post">
 <!-- Campo de nombre de usuario con su ícono. -->
 <div class="grupo-campo">
 <!-- Ícono de usuario. -->
 <span class="contenedor-icono">
 <i class="fa-solid fa-user" aria-hidden="true"></i>
 </span>
17
 <!-- Campo donde el usuario escribe su nombre de usuario. -->
 <input type="text"
 id="nombreUsuario"
name="nombreUsuario"
placeholder="Usuario"
autocomplete="username"
aria-label="Usuario"
 required>
 </div>
 <!-- Campo de contraseña con opción para mostrar u ocultar su contenido. -->
 <div class="grupo-campo">
 <!-- Ícono de candado. -->
 <span class="contenedor-icono">
 <i class="fa-solid fa-lock" aria-hidden="true"></i>
 </span>
 <!-- Campo donde el usuario escribe su contraseña. -->
 <input type="password"
 id="clave"
name="clave"
placeholder="Contraseña"
autocomplete="current-password"
 aria-label="Contraseña"
 required>
 <!-- Botón para mostrar u ocultar la contraseña. -->
 <button type="button"
 id="btnMostrarClave"
class="boton-ver-clave"
 aria-label="Mostrar contraseña"
 title="Mostrar contraseña">
 <i class="fa-solid fa-eye" aria-hidden="true"></i>
 </button>
 </div>
 <!-- Botón para enviar las credenciales al servlet. -->
 <button type="submit">Ingresar</button>
 </form>
 </section>
 </main>
 <!-- Pie de página del sistema. -->
 <footer>
 <p>&copy; 2026 JavaSysWeb. Todos los derechos reservados.</p>
 </footer>
 <!-- Controla la visualización de la contraseña. -->
 <script>
 // Obtiene el campo de contraseña y el botón del ojo.
 const campoClave = document.getElementById("clave");
 const botonMostrar = document.getElementById("btnMostrarClave");
 // Detecta cuando el usuario presiona el botón.
 botonMostrar.addEventListener("click", function() {
 // Comprueba si la contraseña está oculta.
 const estaOculta = campoClave.type === "password";
 // Cambia el tipo de campo para mostrar u ocultar la contraseña.
 campoClave.type = estaOculta ? "text" : "password";
 // Cambia el ícono del ojo según el estado del campo.
 botonMostrar.innerHTML = estaOculta
 ? '<i class="fa-solid fa-eye-slash" aria-hidden="true"></i>'
 : '<i class="fa-solid fa-eye" aria-hidden="true"></i>';
 // Actualiza la descripción del botón.
 botonMostrar.setAttribute(
 "aria-label",
 estaOculta ? "Ocultar contraseña" : "Mostrar contraseña"
 );
 // Actualiza el texto de ayuda del botón.
 botonMostrar.title = estaOculta
 ? "Ocultar contraseña"
 : "Mostrar contraseña";
 });
 </script>
</body>
</html>