<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%@ page import="com.sysventas.javasysweb_.model.HistorialOperaciones" %>
<%@ page import="java.util.List" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String nombreCompleto = usuario.getNombreCompleto() != null ? usuario.getNombreCompleto() : "";
    String nombreUsuario = usuario.getNombreUsuario() != null ? usuario.getNombreUsuario() : "";
    String nombreRol = usuario.getNombreRol() != null ? usuario.getNombreRol() : "";
    boolean esAdmin = "Administrador".equalsIgnoreCase(nombreRol);

    HistorialOperaciones historial = (HistorialOperaciones) session.getAttribute("historial");
    List<String> listaAcciones = historial != null ? historial.getListaAcciones() : null;
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Justo &amp; Bueno - Menú Principal</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/menuPrincipal.css">
</head>
<body>
    <header class="barra-superior">
        <a href="${pageContext.request.contextPath}/inicio" class="logo-sistema">
            <span class="logo-badge"><i class="fa-solid fa-basket-shopping" aria-hidden="true"></i></span>
            <span><span class="nombre-azul">Justo</span> <span class="nombre-blanco">&amp; Bueno</span></span>
            <span class="sub-marca">Control de Inventario</span>
        </a>
        <div class="usuario-sesion">
            <i class="fa-solid fa-circle-user" aria-hidden="true"></i>
            <div class="datos-usuario">
                <span class="usuario-nombre"><%= nombreUsuario %></span>
                <span class="usuario-rol"><%= nombreRol %></span>
            </div>
        </div>
    </header>

    <div class="contenedor-principal">
        <aside class="menu-lateral">
            <nav>
                <ul>
                    <li class="opcion-menu activa">
                        <a href="${pageContext.request.contextPath}/inicio">
                            <i class="fa-solid fa-house" aria-hidden="true"></i>
                            <span>Inicio</span>
                        </a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/unidades">
                            <i class="fa-solid fa-scale-balanced" aria-hidden="true"></i>
                            <span>Unidades de Medida</span>
                        </a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/categorias">
                            <i class="fa-solid fa-folder-open" aria-hidden="true"></i>
                            <span>Categorías</span>
                        </a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/productos">
                            <i class="fa-solid fa-boxes-stacked" aria-hidden="true"></i>
                            <span>Productos</span>
                        </a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/clientes">
                            <i class="fa-solid fa-users" aria-hidden="true"></i>
                            <span>Clientes</span>
                        </a>
                    </li>
                    <li class="opcion-menu opcion-salir">
                        <form action="${pageContext.request.contextPath}/cerrarSesion" method="post">
                            <button type="submit">
                                <i class="fa-solid fa-right-from-bracket" aria-hidden="true"></i>
                                <span>Cerrar Sesión</span>
                            </button>
                        </form>
                    </li>
                </ul>
            </nav>
        </aside>

        <main class="contenido-principal">
            <% if (request.getParameter("claveActualizada") != null) { %>
            <div class="alerta-exito">
                <i class="fa-solid fa-circle-check"></i>
                <span>¡Su contraseña se actualizó correctamente! Ya puede utilizar todas las funciones.</span>
            </div>
            <% } %>

            <section class="bienvenida">
                <h1>¡Bienvenido, <%= nombreCompleto %>!</h1>
                <p>Panel de gestión del supermercado Justo &amp; Bueno. Seleccione un módulo para administrar el inventario.</p>
            </section>

            <section class="panel-modulos">
                <a href="${pageContext.request.contextPath}/unidades" class="tarjeta-modulo tarjeta-unidades">
                    <div class="tarjeta-icono-wrap"><i class="fa-solid fa-scale-balanced" aria-hidden="true"></i></div>
                    <h2>Unidades de Medida</h2>
                    <p>Gestionar unidades base y factores de equivalencia.</p>
                </a>

                <a href="${pageContext.request.contextPath}/categorias" class="tarjeta-modulo tarjeta-categorias">
                    <div class="tarjeta-icono-wrap"><i class="fa-solid fa-folder-open" aria-hidden="true"></i></div>
                    <h2>Categorías</h2>
                    <p>Organizar pasillos y familias de productos de tienda.</p>
                </a>

                <a href="${pageContext.request.contextPath}/productos" class="tarjeta-modulo tarjeta-productos">
                    <div class="tarjeta-icono-wrap"><i class="fa-solid fa-boxes-stacked" aria-hidden="true"></i></div>
                    <h2>Productos</h2>
                    <p>Administrar catálogo, precios, existencias y alertas de stock.</p>
                </a>

                <a href="${pageContext.request.contextPath}/clientes" class="tarjeta-modulo tarjeta-clientes">
                    <div class="tarjeta-icono-wrap"><i class="fa-solid fa-users" aria-hidden="true"></i></div>
                    <h2>Clientes</h2>
                    <p>Administrar cartera de clientes, cédulas, RUC y contacto.</p>
                    <% if (!esAdmin) { %>
                    <span style="margin-top: 8px; font-size: 11px; font-weight: 700; color: #b45309;">
                        <i class="fa-solid fa-lock" aria-hidden="true"></i> Acceso solo Administrador
                    </span>
                    <% } %>
                </a>
            </section>

            <section class="seccion-historial">
                <h3>
                    <i class="fa-solid fa-clock-rotate-left"></i>
                    Actividad Reciente en Sesión
                </h3>
                <% if (listaAcciones != null && !listaAcciones.isEmpty()) { %>
                    <ul class="lista-historial">
                        <% for (String accion : listaAcciones) { %>
                            <li class="item-historial">
                                <i class="fa-solid fa-check" style="color: #ca8a04; margin-right: 6px;"></i>
                                <%= accion %>
                            </li>
                        <% } %>
                    </ul>
                <% } else { %>
                    <p style="font-size: 13px; color: #64748b;">No hay acciones registradas en esta sesión todavía.</p>
                <% } %>
            </section>
        </main>
    </div>
</body>
</html>
