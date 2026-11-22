<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%@ page import="com.sysventas.javasysweb_.model.Categoria" %>
<%@ page import="java.util.List" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    List<Categoria> lista = (List<Categoria>) request.getAttribute("listaCategorias");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JavaSysWeb - Categorías</title>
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
                    <li class="opcion-menu">
                        <a href="${pageContext.request.contextPath}/unidades">
                            <i class="fa-solid fa-scale-balanced"></i>
                            <span>Unidades de Medida</span>
                        </a>
                    </li>
                    <li class="opcion-menu activa">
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
                <h1>Gestión de Categorías</h1>
                <p>Clasificación de productos y asignación de unidades de medida predeterminadas.</p>
            </div>

            <% if (request.getParameter("exito") != null) { %>
            <div class="alerta-exito">
                <i class="fa-solid fa-circle-check"></i>
                <span><%= request.getParameter("exito") %></span>
            </div>
            <% } %>

            <% if (request.getAttribute("error") != null) { %>
            <div class="alerta-error">
                <i class="fa-solid fa-circle-exclamation"></i>
                <span><%= request.getAttribute("error") %></span>
            </div>
            <% } %>

            <section class="panel-tabla">
                <div class="tabla-cabecera-acciones">
                    <a href="${pageContext.request.contextPath}/categorias?accion=nuevo" class="btn-nuevo">
                        <i class="fa-solid fa-plus"></i> Nueva Categoría
                    </a>
                    <div class="buscador-caja">
                        <i class="fa-solid fa-magnifying-glass" style="color: #64748b;"></i>
                        <input type="text" id="filtroTabla" placeholder="Buscar categoría..." onkeyup="filtrarTabla()">
                    </div>
                </div>

                <table class="tabla-datos" id="tablaCategorias">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>Nombre</th>
                            <th>Unidad de Medida</th>
                            <th>Estado</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (lista != null && !lista.isEmpty()) {
                            int contador = 1;
                            for (Categoria c : lista) { %>
                        <tr>
                            <td><%= contador++ %></td>
                            <td><strong><%= c.getNombre() %></strong></td>
                            <td><%= c.getNombreUnidadMedida() != null ? c.getNombreUnidadMedida() : "ID: " + c.getIdUnidadMedida() %></td>
                            <td>
                                <% if (c.isActivo()) { %>
                                    <span class="badge-activo">Activo</span>
                                <% } else { %>
                                    <span class="badge-inactivo">Inactivo</span>
                                <% } %>
                            </td>
                            <td>
                                <div class="acciones-celda">
                                    <a href="${pageContext.request.contextPath}/categorias?accion=editar&id=<%= c.getIdCategoria() %>"
                                       class="btn-accion-editar" title="Editar">
                                        <i class="fa-solid fa-pen"></i>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/categorias?accion=cambiarEstado&id=<%= c.getIdCategoria() %>"
                                       class="btn-accion-toggle <%= c.isActivo() ? "" : "reactivar" %>"
                                       title="<%= c.isActivo() ? "Desactivar" : "Activar" %>"
                                       onclick="return confirm('¿Desea cambiar el estado de esta categoría?');">
                                        <i class="fa-solid <%= c.isActivo() ? "fa-trash" : "fa-check" %>"></i>
                                    </a>
                                </div>
                            </td>
                        </tr>
                        <%  }
                        } else { %>
                        <tr>
                            <td colspan="5" style="text-align: center; color: #64748b; padding: 20px;">
                                No hay categorías registradas.
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </section>
        </main>
    </div>

    <script>
        function filtrarTabla() {
            const input = document.getElementById("filtroTabla");
            const filter = input.value.toUpperCase();
            const table = document.getElementById("tablaCategorias");
            const tr = table.getElementsByTagName("tr");

            for (let i = 1; i < tr.length; i++) {
                let textoFila = tr[i].textContent || tr[i].innerText;
                if (textoFila.toUpperCase().indexOf(filter) > -1) {
                    tr[i].style.display = "";
                } else {
                    tr[i].style.display = "none";
                }
            }
        }
    </script>
</body>
</html>
