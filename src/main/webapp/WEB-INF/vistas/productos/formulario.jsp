<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%@ page import="com.sysventas.javasysweb_.model.Producto" %>
<%@ page import="com.sysventas.javasysweb_.model.Categoria" %>
<%@ page import="java.util.List" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    Producto p = (Producto) request.getAttribute("producto");
    boolean esEdicion = (p != null);
    boolean esAdmin = "Administrador".equalsIgnoreCase(usuario.getNombreRol());
    List<Categoria> listaCategorias = (List<Categoria>) request.getAttribute("listaCategorias");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Justo &amp; Bueno - <%= esEdicion ? "Editar" : "Nuevo" %> Producto</title>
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
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/categorias"><i class="fa-solid fa-folder-open"></i><span>Categorías</span></a>
                    </li>
                    <li class="opcion-menu activa">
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
                <h2><%= esEdicion ? "Editar Producto" : "Nuevo Producto" %></h2>

                <form action="${pageContext.request.contextPath}/productos" method="post">
                    <input type="hidden" name="accion" value="<%= esEdicion ? "actualizar" : "guardar" %>">
                    <% if (esEdicion) { %>
                        <input type="hidden" name="id" value="<%= p.getIdProducto() %>">
                    <% } %>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="codigo">Código del producto *</label>
                            <input type="text" id="codigo" name="codigo"
                                   value="<%= esEdicion ? p.getCodigo() : "" %>"
                                   placeholder="Ej: JB-ABA03" required>
                        </div>
                        <div class="campo-crud">
                            <label for="idCategoria">Categoría *</label>
                            <select id="idCategoria" name="idCategoria" required>
                                <option value="">-- Seleccione una categoría --</option>
                                <% if (listaCategorias != null) {
                                    for (Categoria c : listaCategorias) {
                                        boolean seleccionada = esEdicion && (c.getIdCategoria() == p.getIdCategoria());
                                %>
                                    <option value="<%= c.getIdCategoria() %>" <%= seleccionada ? "selected" : "" %>>
                                        <%= c.getNombre() %>
                                    </option>
                                <%  }
                                } %>
                            </select>
                        </div>
                    </div>

                    <div class="form-fila">
                        <div class="campo-crud" style="flex: 2;">
                            <label for="descripcion">Descripción *</label>
                            <input type="text" id="descripcion" name="descripcion"
                                   value="<%= esEdicion ? p.getDescripcion() : "" %>"
                                   placeholder="Ej: Leche Entera UHT 1L" required>
                        </div>
                    </div>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="precioCompra">Precio de Compra ($) *</label>
                            <input type="number" step="0.01" min="0" id="precioCompra" name="precioCompra"
                                   value="<%= esEdicion ? p.getPrecioCompra() : "0.00" %>" required>
                        </div>
                        <div class="campo-crud">
                            <label for="precioVenta">Precio de Venta ($) *</label>
                            <input type="number" step="0.01" min="0" id="precioVenta" name="precioVenta"
                                   value="<%= esEdicion ? p.getPrecioVenta() : "0.00" %>" required>
                        </div>
                        <div class="campo-crud">
                            <label for="cantidad">Cantidad en Stock *</label>
                            <input type="number" min="0" id="cantidad" name="cantidad"
                                   value="<%= esEdicion ? p.getCantidad() : "0" %>" required>
                        </div>
                        <div class="campo-crud">
                            <label for="unidadesVendidas">Unidades Vendidas</label>
                            <input type="number" min="0" id="unidadesVendidas" name="unidadesVendidas"
                                   value="<%= esEdicion ? p.getUnidadesVendidas() : "0" %>" required>
                        </div>
                    </div>

                    <% if (esAdmin) { %>
                    <div class="form-fila" style="margin-top: 10px;">
                        <label style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 600; cursor: pointer;">
                            <input type="checkbox" name="activo" <%= (!esEdicion || p.isActivo()) ? "checked" : "" %>>
                            Producto Activo en Inventario
                        </label>
                    </div>
                    <% } else if (!esEdicion || p.isActivo()) { %>
                        <input type="hidden" name="activo" value="on">
                    <% } %>

                    <div class="botones-formulario">
                        <a href="${pageContext.request.contextPath}/productos" class="btn-cancelar">Cancelar</a>
                        <button type="submit" class="btn-guardar">Guardar</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</body>
</html>
