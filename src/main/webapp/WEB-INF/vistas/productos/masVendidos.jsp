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
    List<Producto> ranking = (List<Producto>) request.getAttribute("rankingProductos");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Justo &amp; Bueno - Productos Más Vendidos por Categoría</title>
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
            <div class="bienvenida" style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px;">
                <div>
                    <h1>Productos Más Vendidos por Categoría</h1>
                    <p>Top de rotación y líder de ventas en cada pasillo de Justo &amp; Bueno.</p>
                </div>
                <a href="${pageContext.request.contextPath}/productos" class="btn-nuevo" style="background-color: #1e1e1e; color: #ffffff;">
                    <i class="fa-solid fa-arrow-left"></i> Volver al Catálogo
                </a>
            </div>

            <!-- Tarjetas Líder #1 de cada Categoría -->
            <section class="panel-modulos" style="grid-template-columns: repeat(auto-fit, minmax(230px, 1fr)); margin-bottom: 24px;">
                <% if (ranking != null) {
                    for (Producto p : ranking) {
                        if (p.getPosicionCategoria() == 1) { %>
                <div class="tarjeta-modulo" style="min-height: 155px; padding: 18px 20px; border-bottom-color: #ffd100; cursor: default;">
                    <div style="display: flex; justify-content: space-between; width: 100%; align-items: center; margin-bottom: 10px;">
                        <span style="font-size: 11px; font-weight: 800; text-transform: uppercase; background-color: #1e1e1e; color: #ffd100; padding: 4px 9px; border-radius: 999px;">
                            <%= p.getNombreCategoria() %>
                        </span>
                        <span style="font-size: 12px; font-weight: 800; color: #b45309;">
                            <i class="fa-solid fa-trophy" style="color: #eab308;"></i> #1
                        </span>
                    </div>
                    <h2 style="font-size: 15px; margin-bottom: 4px;"><%= p.getDescripcion() %></h2>
                    <p style="margin-bottom: 10px;"><code><%= p.getCodigo() %></code> · $<%= String.format(java.util.Locale.US, "%.2f", p.getPrecioVenta()) %></p>
                    <span class="badge-activo" style="background-color: #fef3c7; color: #92400e;">
                        <%= p.getUnidadesVendidas() %> unidades vendidas
                    </span>
                </div>
                <%      }
                    }
                } %>
            </section>

            <!-- Tabla Completa por Categoría -->
            <section class="panel-tabla">
                <div class="tabla-cabecera-acciones">
                    <h3 style="font-size: 15px; font-weight: 800; color: #1e1e1e;">
                        <i class="fa-solid fa-ranking-star" style="color: #ca8a04; margin-right: 6px;"></i>
                        Ranking Detallado por Categoría
                    </h3>
                    <div class="buscador-caja">
                        <i class="fa-solid fa-magnifying-glass" style="color: #71717a;"></i>
                        <input type="text" id="filtroRanking" placeholder="Filtrar categoría o producto..." onkeyup="filtrarRanking()">
                    </div>
                </div>

                <div class="tabla-responsive">
                    <table class="tabla-datos" id="tablaRanking">
                        <thead>
                            <tr>
                                <th>Categoría</th>
                                <th>Puesto</th>
                                <th>Código</th>
                                <th>Producto</th>
                                <th>Precio Venta</th>
                                <th>Stock Actual</th>
                                <th>Unidades Vendidas</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (ranking != null && !ranking.isEmpty()) {
                                for (Producto p : ranking) { %>
                            <tr>
                                <td><strong><%= p.getNombreCategoria() %></strong></td>
                                <td>
                                    <% if (p.getPosicionCategoria() == 1) { %>
                                        <span class="badge-bajo"><i class="fa-solid fa-trophy"></i> #1 Más vendido</span>
                                    <% } else { %>
                                        <span style="font-weight: 700; color: #52525b;">#<%= p.getPosicionCategoria() %></span>
                                    <% } %>
                                </td>
                                <td><code><%= p.getCodigo() %></code></td>
                                <td><%= p.getDescripcion() %></td>
                                <td>$<%= String.format(java.util.Locale.US, "%.2f", p.getPrecioVenta()) %></td>
                                <td>
                                    <% if (p.getCantidad() == 0) { %>
                                        <span class="badge-agotado">0 · Agotado</span>
                                    <% } else if (p.getCantidad() < 15) { %>
                                        <span class="badge-bajo"><%= p.getCantidad() %> · Bajo</span>
                                    <% } else { %>
                                        <span class="badge-stock-ok"><%= p.getCantidad() %></span>
                                    <% } %>
                                </td>
                                <td><strong style="font-size: 14px; color: #1e1e1e;"><%= p.getUnidadesVendidas() %></strong> und.</td>
                            </tr>
                            <%  }
                            } else { %>
                            <tr>
                                <td colspan="7" style="text-align: center; color: #71717a; padding: 20px;">
                                    No hay productos activos para mostrar en el ranking.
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
        function filtrarRanking() {
            const filter = document.getElementById("filtroRanking").value.toUpperCase();
            const tr = document.getElementById("tablaRanking").getElementsByTagName("tr");
            for (let i = 1; i < tr.length; i++) {
                let texto = tr[i].textContent || tr[i].innerText;
                tr[i].style.display = texto.toUpperCase().indexOf(filter) > -1 ? "" : "none";
            }
        }
    </script>
</body>
</html>
