<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sysventas.javasysweb_.model.Usuario" %>
<%@ page import="com.sysventas.javasysweb_.model.Cliente" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");
    if (usuario == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    Cliente c = (Cliente) request.getAttribute("cliente");
    boolean esEdicion = (c != null);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JavaSysWeb - <%= esEdicion ? "Editar" : "Nuevo" %> Cliente</title>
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
                    <li class="opcion-menu activa">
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
                <h2><%= esEdicion ? "Editar Cliente" : "Nuevo Cliente" %></h2>

                <form action="${pageContext.request.contextPath}/clientes" method="post">
                    <input type="hidden" name="accion" value="<%= esEdicion ? "actualizar" : "guardar" %>">
                    <% if (esEdicion) { %>
                        <input type="hidden" name="id" value="<%= c.getIdCliente() %>">
                    <% } %>

                    <div class="form-fila">
                        <div class="campo-crud" style="flex: 2;">
                            <label for="nombreCompleto">Nombre Completo o Razón Social *</label>
                            <input type="text" id="nombreCompleto" name="nombreCompleto"
                                   value="<%= esEdicion ? c.getNombreCompleto() : "" %>"
                                   placeholder="Ej: Distribuidora Sol S.A. / Juan Pérez" required>
                        </div>
                    </div>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="tipoDocumento">Tipo de Documento *</label>
                            <select id="tipoDocumento" name="tipoDocumento" required>
                                <option value="Cédula" <%= (esEdicion && "Cédula".equals(c.getTipoDocumento())) ? "selected" : "" %>>Cédula</option>
                                <option value="RUC" <%= (esEdicion && "RUC".equals(c.getTipoDocumento())) ? "selected" : "" %>>RUC</option>
                                <option value="Pasaporte" <%= (esEdicion && "Pasaporte".equals(c.getTipoDocumento())) ? "selected" : "" %>>Pasaporte</option>
                            </select>
                        </div>
                        <div class="campo-crud">
                            <label for="numeroDocumento">Número de Documento *</label>
                            <input type="text" id="numeroDocumento" name="numeroDocumento"
                                   value="<%= esEdicion ? c.getNumeroDocumento() : "" %>"
                                   placeholder="Ej: 8-123-456" required>
                        </div>
                    </div>

                    <div class="form-fila">
                        <div class="campo-crud">
                            <label for="telefono">Teléfono</label>
                            <input type="text" id="telefono" name="telefono"
                                   value="<%= (esEdicion && c.getTelefono() != null) ? c.getTelefono() : "" %>"
                                   placeholder="Ej: +507 6543-2109">
                        </div>
                        <div class="campo-crud">
                            <label for="email">Correo Electrónico</label>
                            <input type="email" id="email" name="email"
                                   value="<%= (esEdicion && c.getEmail() != null) ? c.getEmail() : "" %>"
                                   placeholder="Ej: cliente@ejemplo.com">
                        </div>
                    </div>

                    <div class="form-fila">
                        <div class="campo-crud" style="flex: 2;">
                            <label for="direccion">Dirección</label>
                            <input type="text" id="direccion" name="direccion"
                                   value="<%= (esEdicion && c.getDireccion() != null) ? c.getDireccion() : "" %>"
                                   placeholder="Ej: Bethania, Vía España, Panamá">
                        </div>
                    </div>

                    <div class="form-fila" style="margin-top: 10px;">
                        <label style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 600; cursor: pointer;">
                            <input type="checkbox" name="activo" <%= (!esEdicion || c.isActivo()) ? "checked" : "" %>>
                            Cliente Activo
                        </label>
                    </div>

                    <div class="botones-formulario">
                        <a href="${pageContext.request.contextPath}/clientes" class="btn-cancelar">Cancelar</a>
                        <button type="submit" class="btn-guardar">Guardar</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</body>
</html>
