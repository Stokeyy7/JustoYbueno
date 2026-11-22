<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%@ page import="com.sysventas.javasysweb_.model.UnidadMedida" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    UnidadMedida u = (UnidadMedida) request.getAttribute("unidad");
    boolean esEdicion = (u != null);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JavaSysWeb - <%= esEdicion ? "Editar" : "Nueva" %> Unidad de Medida</title>
    <!-- Fuentes e Iconos -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/menuPrincipal.css">
</head>
<body>
    <header class="barra-superior">
        <div class="logo-sistema">
            <i class="fa-solid fa-cart-shopping" aria-hidden="true"></i>
            <span><span class="nombre-azul">Java</span><span class="nombre-blanco">SysWeb</span></span>
        </div>
        <div class="usuario-sesion">
            <i class="fa-solid fa-circle-user" aria-hidden="true"></i>
            <div class="datos-usuario">
                <span class="usuario-nombre"><%= usuario.getNombreUsuario() %></span>
                <span class="usuario-rol"><%= usuario.getNombreRol() %></span>
            </div>
        </div>
    </header>

    <div class="contenedor-principal">
        <aside class="menu-lateral">
            <nav>
                <ul>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/inicio">
                            <i class="fa-solid fa-house"></i>
                            <span>Inicio</span>
                        </a>
                    </li>
                    <li class="opcion-menu activa">
                        <a href="${pageContext.request.contextPath}/unidades">
                            <i class="fa-solid fa-scale-balanced"></i>
                            <span>Unidades de Medida</span>
                        </a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/categorias">
                            <i class="fa-solid fa-folder-open"></i>
                            <span>Categorías</span>
                        </a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/productos">
                            <i class="fa-solid fa-boxes-stacked"></i>
                            <span>Productos</span>
                        </a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/clientes">
                            <i class="fa-solid fa-users"></i>
                            <span>Clientes</span>
                        </a>
                    </li>
                </ul>
            </nav>
        </aside>

        <main class="contenido-principal">
            <div class="contenedor-form-crud">
                <h2><%= esEdicion ? "Editar Unidad de Medida" : "Nueva Unidad de Medida" %></h2>

                <form action="${pageContext.request.contextPath}/unidades" method="post">
                    <input type="hidden" name="accion" value="<%= esEdicion ? "actualizar" : "guardar" %>">
                    <% if (esEdicion) { %>
                        <input type="hidden" name="id" value="<%= u.getIdUnidadMedida() %>">
                    <% } %>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="nombre">Nombre de la unidad *</label>
                            <input type="text" id="nombre" name="nombre"
                                   value="<%= esEdicion ? u.getNombre() : "" %>"
                                   placeholder="Ej: Unidad, Kilogramo, Litro" required>
                        </div>
                        <div class="campo-crud">
                            <label for="simbolo">Símbolo *</label>
                            <input type="text" id="simbolo" name="simbolo"
                                   value="<%= esEdicion ? u.getSimbolo() : "" %>"
                                   placeholder="Ej: und, kg, lt" required>
                        </div>
                    </div>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="unidadBase">Unidad base *</label>
                            <input type="text" id="unidadBase" name="unidadBase"
                                   value="<%= esEdicion ? u.getUnidadBase() : "" %>"
                                   placeholder="Ej: und, g, ml" required>
                        </div>
                        <div class="campo-crud">
                            <label for="valorEquivalente">Valor equivalente *</label>
                            <input type="number" step="0.01" id="valorEquivalente" name="valorEquivalente"
                                   value="<%= esEdicion ? u.getValorEquivalente() : "1.00" %>"
                                   required>
                        </div>
                    </div>

                    <div class="form-fila" style="margin-top: 10px;">
                        <label style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 600; cursor: pointer;">
                            <input type="checkbox" name="activo" <%= (!esEdicion || u.isActivo()) ? "checked" : "" %>>
                            Unidad de Medida Activa
                        </label>
                    </div>

                    <div class="botones-formulario">
                        <a href="${pageContext.request.contextPath}/unidades" class="btn-cancelar">Cancelar</a>
                        <button type="submit" class="btn-guardar">Guardar</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</body>
</html>
