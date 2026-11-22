<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JavaSysWeb - Iniciar sesión</title>
    <!-- Tipografía Montserrat -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- Iconos Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <!-- Estilos CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
    <main>
        <section class="formulario">
            <header class="encabezado">
                <div class="marca">
                    <i class="fa-solid fa-cart-shopping icono-carrito" aria-hidden="true"></i>
                    <div class="marca-texto">
                        <h1>
                            <span class="nombre-azul">Java</span><span class="nombre-oscuro">SysWeb</span>
                        </h1>
                        <p>Sistema de Gestión de Inventario</p>
                    </div>
                </div>
            </header>

            <% if (request.getAttribute("error") != null) { %>
            <div class="mensaje-error">
                <i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>
                <%= request.getAttribute("error") %>
            </div>
            <% } %>

            <% if (request.getAttribute("exito") != null) { %>
            <div class="mensaje-exito" style="max-width: 525px; margin: 0 auto 18px; padding: 12px 14px; border: 1px solid #bbf7d0; border-radius: 7px; background-color: #f0fdf4; color: #166534; font-size: 14px;">
                <i class="fa-solid fa-circle-check" aria-hidden="true"></i>
                <%= request.getAttribute("exito") %>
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

                <button type="submit">Ingresar</button>
            </form>
        </section>
    </main>

    <footer>
        <p>&copy; 2026 JavaSysWeb. Todos los derechos reservados.</p>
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
