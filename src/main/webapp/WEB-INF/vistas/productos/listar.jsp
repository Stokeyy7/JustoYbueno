<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%@ page import="com.sysventas.javasysweb_.model.Producto" %>
<%@ page import="java.util.List" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    List<Producto> lista = (List<Producto>) request.getAttribute("listaProductos");
    boolean esAdmin = "Administrador".equalsIgnoreCase(usuario.getNombreRol());
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Justo &amp; Bueno - Productos</title>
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
                    <li class="opcion-menu opcion-salir">
                        <form action="${pageContext.request.contextPath}/cerrarSesion" method="post">
                            <button type="submit">
                                <i class="fa-solid fa-right-from-bracket"></i>
                                <span>Cerrar Sesión</span>
                            </button>
                        </form>
                    </li>
                </ul>
            </nav>
        </aside>

        <main class="contenido-principal">
            <div class="bienvenida">
                <h1>Catálogo de Productos</h1>
                <p>Gestión de inventario de góndola Justo &amp; Bueno, precios y alertas de stock.</p>
            </div>

            <% if (request.getParameter("exito") != null) { %>
            <div class="alerta-exito">
                <i class="fa-solid fa-circle-check"></i>
                <span><%= request.getParameter("exito") %></span>
            </div>
            <% } %>

            <% String errMsg = request.getAttribute("error") != null ? (String) request.getAttribute("error") : request.getParameter("error");
               if (errMsg != null) { %>
            <div class="alerta-error">
                <i class="fa-solid fa-circle-exclamation"></i>
                <span><%= errMsg %></span>
            </div>
            <% } %>

            <section class="panel-tabla">
                <div class="tabla-cabecera-acciones">
                    <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                        <a href="${pageContext.request.contextPath}/productos?accion=nuevo" class="btn-nuevo">
                            <i class="fa-solid fa-plus"></i> Nuevo Producto
                        </a>
                        <a href="${pageContext.request.contextPath}/productos?accion=masVendidos" class="btn-nuevo" style="background-color: #1e1e1e; color: #ffd100;">
                            <i class="fa-solid fa-trophy"></i> Más Vendidos por Categoría
                        </a>
                    </div>
                    <div class="buscador-caja">
                        <i class="fa-solid fa-magnifying-glass" style="color: #71717a;"></i>
                        <input type="text" id="filtroTabla" placeholder="Buscar código o producto..." onkeyup="filtrarTabla()">
                    </div>
                </div>

                <div class="tabla-responsive">
                    <table class="tabla-datos" id="tablaProductos">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Código</th>
                                <th>Descripción</th>
                                <th>Categoría</th>
                                <th>P. Compra</th>
                                <th>P. Venta</th>
                                <th>Stock</th>
                                <th>Vendidos</th>
                                <th>Estado</th>
                                <th>Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (lista != null && !lista.isEmpty()) {
                                int contador = 1;
                                for (Producto p : lista) { %>
                            <tr>
                                <td><%= contador++ %></td>
                                <td><code><%= p.getCodigo() %></code></td>
                                <td><strong><%= p.getDescripcion() %></strong></td>
                                <td><%= p.getNombreCategoria() != null ? p.getNombreCategoria() : "ID: " + p.getIdCategoria() %></td>
                                <td>$<%= String.format(java.util.Locale.US, "%.2f", p.getPrecioCompra()) %></td>
                                <td><strong>$<%= String.format(java.util.Locale.US, "%.2f", p.getPrecioVenta()) %></strong></td>
                                <td>
                                    <% if (p.getCantidad() == 0) { %>
                                        <span class="badge-agotado">0 · Agotado</span>
                                    <% } else if (p.getCantidad() < 15) { %>
                                        <span class="badge-bajo"><%= p.getCantidad() %> · Stock bajo</span>
                                    <% } else { %>
                                        <span class="badge-stock-ok"><%= p.getCantidad() %></span>
                                    <% } %>
                                </td>
                                <td><strong><%= p.getUnidadesVendidas() %></strong> und.</td>
                                <td>
                                    <% if (p.isActivo()) { %>
                                        <span class="badge-activo">Activo</span>
                                    <% } else { %>
                                        <span class="badge-inactivo">Inactivo</span>
                                    <% } %>
                                </td>
                                <td>
                                    <div class="acciones-celda">
                                        <a href="${pageContext.request.contextPath}/productos?accion=editar&id=<%= p.getIdProducto() %>"
                                           class="btn-accion-editar" title="Editar">
                                            <i class="fa-solid fa-pen"></i>
                                        </a>
                                        <% if (esAdmin) { %>
                                        <a href="${pageContext.request.contextPath}/productos?accion=cambiarEstado&id=<%= p.getIdProducto() %>"
                                           class="btn-accion-toggle <%= p.isActivo() ? "" : "reactivar" %>"
                                           title="<%= p.isActivo() ? "Desactivar" : "Activar" %>"
                                           onclick="return confirm('¿Desea cambiar el estado de este producto?');">
                                            <i class="fa-solid <%= p.isActivo() ? "fa-trash" : "fa-check" %>"></i>
                                        </a>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <%  }
                            } else { %>
                            <tr>
                                <td colspan="10" style="text-align: center; color: #71717a; padding: 20px;">
                                    No hay productos registrados en el inventario.
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </section>
        </main>
    </div>

    <script>
        function filtrarTabla() {
            const filter = document.getElementById("filtroTabla").value.toUpperCase();
            const tr = document.getElementById("tablaProductos").getElementsByTagName("tr");
            for (let i = 1; i < tr.length; i++) {
                let texto = tr[i].textContent || tr[i].innerText;
                tr[i].style.display = texto.toUpperCase().indexOf(filter) > -1 ? "" : "none";
            }
        }
    </script>
</body>
</html>
