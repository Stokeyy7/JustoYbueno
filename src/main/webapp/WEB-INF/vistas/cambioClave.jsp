<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Justo &amp; Bueno - Cambio de Contraseña</title>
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
                        <i class="fa-solid fa-key" aria-hidden="true"></i>
                    </div>
                    <div class="marca-texto">
                        <h1>
                            <span class="nombre-amarillo">Cambio</span><span class="nombre-oscuro"> Obligatorio</span>
                        </h1>
                        <p>Actualiza tu contraseña temporal para continuar.</p>
                    </div>
                </div>
            </header>

            <% if (request.getAttribute("error") != null) { %>
            <div class="mensaje-error">
                <i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>
                <span><%= request.getAttribute("error") %></span>
            </div>
            <% } %>

            <form action="${pageContext.request.contextPath}/cambiarClave" method="post">
                <div class="grupo-campo">
                    <span class="contenedor-icono">
                        <i class="fa-solid fa-lock" aria-hidden="true"></i>
                    </span>
                    <input type="password"
                           id="claveActual"
                           name="claveActual"
                           placeholder="Contraseña Actual / Temporal"
                           required>
                </div>

                <div class="grupo-campo">
                    <span class="contenedor-icono">
                        <i class="fa-solid fa-shield-halved" aria-hidden="true"></i>
                    </span>
                    <input type="password"
                           id="nuevaClave"
                           name="nuevaClave"
                           placeholder="Nueva Contraseña (mínimo 6 caracteres)"
                           required>
                </div>

                <div class="grupo-campo">
                    <span class="contenedor-icono">
                        <i class="fa-solid fa-circle-check" aria-hidden="true"></i>
                    </span>
                    <input type="password"
                           id="confirmarClave"
                           name="confirmarClave"
                           placeholder="Confirmar Nueva Contraseña"
                           required>
                </div>

                <button type="submit">Actualizar y Entrar a Tienda</button>
            </form>
        </section>
    </main>

    <footer>
        <p>&copy; 2026 Justo &amp; Bueno. Todos los derechos reservados.</p>
    </footer>
</body>
</html>
