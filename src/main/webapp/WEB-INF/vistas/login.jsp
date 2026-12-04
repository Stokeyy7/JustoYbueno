<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Justo &amp; Bueno - Iniciar sesión</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
    <main>
        <section class="formulario">
            <header class="encabezado">
                <div class="marca">
                    <div class="marca-icono-caja">
                        <i class="fa-solid fa-basket-shopping" aria-hidden="true"></i>
                    </div>
                    <div class="marca-texto">
                        <h1>
                            <span class="nombre-amarillo">Justo</span><span class="nombre-oscuro"> &amp; Bueno</span>
                        </h1>
                        <p>Sistema de Gestión de Inventario de Tienda</p>
                    </div>
                </div>
            </header>

            <% if (request.getAttribute("error") != null) { %>
            <div class="mensaje-error">
                <i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>
                <span><%= request.getAttribute("error") %></span>
            </div>
            <% } %>

            <% if (request.getAttribute("exito") != null) { %>
            <div class="mensaje-exito">
                <i class="fa-solid fa-circle-check" aria-hidden="true"></i>
                <span><%= request.getAttribute("exito") %></span>
            </div>
            <% } %>

            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="grupo-campo">
                    <span class="contenedor-icono">
                        <i class="fa-solid fa-user" aria-hidden="true"></i>
                    </span>
                    <input type="text"
                           id="nombreUsuario"
                           name="nombreUsuario"
                           placeholder="Usuario"
                           autocomplete="username"
                           aria-label="Usuario"
                           value="<%= request.getAttribute("nombreUsuarioAnterior") != null ? request.getAttribute("nombreUsuarioAnterior") : "" %>"
                           required>
                </div>

                <div class="grupo-campo">
                    <span class="contenedor-icono">
                        <i class="fa-solid fa-lock" aria-hidden="true"></i>
                    </span>
                    <input type="password"
                           id="clave"
                           name="clave"
                           placeholder="Contraseña"
                           autocomplete="current-password"
                           aria-label="Contraseña"
                           required>
                    <button type="button"
                            id="btnMostrarClave"
                            class="boton-ver-clave"
                            aria-label="Mostrar contraseña"
                            title="Mostrar contraseña">
                        <i class="fa-solid fa-eye" aria-hidden="true"></i>
                    </button>
                </div>

                <button type="submit">Ingresar al Sistema</button>
            </form>
        </section>
    </main>

    <footer>
        <p>&copy; 2026 Justo &amp; Bueno. Todos los derechos reservados.</p>
    </footer>

    <script>
        const campoClave = document.getElementById("clave");
        const botonMostrar = document.getElementById("btnMostrarClave");

        botonMostrar.addEventListener("click", function() {
            const estaOculta = campoClave.type === "password";
            campoClave.type = estaOculta ? "text" : "password";
            botonMostrar.innerHTML = estaOculta
                ? '<i class="fa-solid fa-eye-slash" aria-hidden="true"></i>'
                : '<i class="fa-solid fa-eye" aria-hidden="true"></i>';
            botonMostrar.setAttribute("aria-label", estaOculta ? "Ocultar contraseña" : "Mostrar contraseña");
            botonMostrar.title = estaOculta ? "Ocultar contraseña" : "Mostrar contraseña";
        });
    </script>
</body>
</html>
