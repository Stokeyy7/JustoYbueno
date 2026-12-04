<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%@ page import="com.sysventas.javasysweb_.model.Categoria" %>
<%@ page import="com.sysventas.javasysweb_.model.UnidadMedida" %>
<%@ page import="java.util.List" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    Categoria c = (Categoria) request.getAttribute("categoria");
    boolean esEdicion = (c != null);
    boolean esAdmin = "Administrador".equalsIgnoreCase(usuario.getNombreRol());
    List<UnidadMedida> listaUnidades = (List<UnidadMedida>) request.getAttribute("listaUnidades");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Justo &amp; Bueno - <%= esEdicion ? "Editar" : "Nueva" %> Categoría</title>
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
                        <a href="${pageContext.request.contextPath}/inicio"><i class="fa-solid fa-house"></i><span>Inicio</span></a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/unidades"><i class="fa-solid fa-scale-balanced"></i><span>Unidades de Medida</span></a>
                    </li>
                    <li class="opcion-menu activa">
                        <a href="${pageContext.request.contextPath}/categorias"><i class="fa-solid fa-folder-open"></i><span>Categorías</span></a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/productos"><i class="fa-solid fa-boxes-stacked"></i><span>Productos</span></a>
                    </li>
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/clientes"><i class="fa-solid fa-users"></i><span>Clientes</span></a>
                    </li>
                </ul>
            </nav>
        </aside>

        <main class="contenido-principal">
            <div class="contenedor-form-crud">
                <h2><%= esEdicion ? "Editar Categoría" : "Nueva Categoría" %></h2>

                <form action="${pageContext.request.contextPath}/categorias" method="post">
                    <input type="hidden" name="accion" value="<%= esEdicion ? "actualizar" : "guardar" %>">
                    <% if (esEdicion) { %>
                        <input type="hidden" name="id" value="<%= c.getIdCategoria() %>">
                    <% } %>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="nombre">Nombre de la categoría *</label>
                            <input type="text" id="nombre" name="nombre"
                                   value="<%= esEdicion ? c.getNombre() : "" %>"
                                   placeholder="Ej: Bebidas, Lácteos, Panadería" required>
                        </div>
                    </div>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="idUnidadMedida">Unidad de Medida predeterminada *</label>
                            <select id="idUnidadMedida" name="idUnidadMedida" required>
                                <option value="">-- Seleccione una unidad --</option>
                                <% if (listaUnidades != null) {
                                    for (UnidadMedida u : listaUnidades) {
                                        boolean seleccionada = esEdicion && (u.getIdUnidadMedida() == c.getIdUnidadMedida());
                                %>
                                    <option value="<%= u.getIdUnidadMedida() %>" <%= seleccionada ? "selected" : "" %>>
                                        <%= u.getNombre() %> (<%= u.getSimbolo() %>)
                                    </option>
                                <%  }
                                } %>
                            </select>
                        </div>
                    </div>

                    <% if (esAdmin) { %>
                    <div class="form-fila" style="margin-top: 10px;">
                        <label style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 600; cursor: pointer;">
                            <input type="checkbox" name="activo" <%= (!esEdicion || c.isActivo()) ? "checked" : "" %>>
                            Categoría Activa
                        </label>
                    </div>
                    <% } else if (!esEdicion || c.isActivo()) { %>
                        <input type="hidden" name="activo" value="on">
                    <% } %>

                    <div class="botones-formulario">
                        <a href="${pageContext.request.contextPath}/categorias" class="btn-cancelar">Cancelar</a>
                        <button type="submit" class="btn-guardar">Guardar</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</body>
</html>
