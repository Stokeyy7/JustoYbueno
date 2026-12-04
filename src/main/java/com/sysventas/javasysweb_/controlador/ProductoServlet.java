package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CategoriaDAO;
import com.sysventas.javasysweb_.dao.ICRUD;
import com.sysventas.javasysweb_.dao.ProductoDAO;
import com.sysventas.javasysweb_.model.Categoria;
import com.sysventas.javasysweb_.model.HistorialOperaciones;
import com.sysventas.javasysweb_.model.Producto;
import com.sysventas.javasysweb_.model.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/productos")
public class ProductoServlet extends HttpServlet {
    private final ICRUD<Producto> dao = new ProductoDAO();
    private final ICRUD<Categoria> categoriaDAO = new CategoriaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        procesarPeticion(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        procesarPeticion(request, response);
    }

    private void procesarPeticion(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession sesion = request.getSession(false);

        String accion = request.getParameter("accion");
        if (accion == null || accion.isBlank()) {
            accion = "listar";
        }

        try {
            switch (accion) {
                case "nuevo":
                    cargarCategorias(request);
                    request.getRequestDispatcher("/WEB-INF/vistas/productos/formulario.jsp").forward(request, response);
                    break;

                case "editar":
                    int idEditar = Integer.parseInt(request.getParameter("id"));
                    Producto prod = dao.obtenerPorId(idEditar);
                    if (prod == null) {
                        response.sendRedirect(request.getContextPath() + "/productos?error=" + codificar("Producto no encontrado."));
                        return;
                    }
                    request.setAttribute("producto", prod);
                    cargarCategorias(request);
                    request.getRequestDispatcher("/WEB-INF/vistas/productos/formulario.jsp").forward(request, response);
                    break;

                case "guardar":
                    guardarProducto(request, response, sesion);
                    break;

                case "actualizar":
                    actualizarProducto(request, response, sesion);
                    break;

                case "cambiarEstado":
                    if (!esAdministrador(sesion)) {
                        response.sendRedirect(request.getContextPath() + "/productos?error=" + codificar("Solo el Administrador puede activar o desactivar productos."));
                        return;
                    }
                    int idEstado = Integer.parseInt(request.getParameter("id"));
                    dao.cambiarEstado(idEstado);
                    registrarHistorial(sesion, "Cambio de estado en Producto ID: " + idEstado);
                    response.sendRedirect(request.getContextPath() + "/productos?exito=" + codificar("Estado modificado correctamente."));
                    break;

                case "masVendidos":
                    List<Producto> ranking = ((ProductoDAO) dao).listarMasVendidosPorCategoria();
                    request.setAttribute("rankingProductos", ranking);
                    request.getRequestDispatcher("/WEB-INF/vistas/productos/masVendidos.jsp").forward(request, response);
                    break;

                case "listar":
                default:
                    List<Producto> lista = dao.listar();
                    request.setAttribute("listaProductos", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/productos/listar.jsp").forward(request, response);
                    break;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/productos?error=" + codificar("Verifique que precios, categoría y stock sean números válidos."));
        } catch (IllegalArgumentException e) {
            response.sendRedirect(request.getContextPath() + "/productos?error=" + codificar(e.getMessage()));
        } catch (SQLException e) {
            getServletContext().log("Error en ProductoServlet", e);
            String msg = e.getMessage() != null && e.getMessage().contains("UNIQUE")
                    ? "Ya existe un producto registrado con ese código."
                    : "Error en base de datos: " + e.getMessage();
            response.sendRedirect(request.getContextPath() + "/productos?error=" + codificar(msg));
        }
    }

    private void cargarCategorias(HttpServletRequest request) throws SQLException {
        List<Categoria> categorias = categoriaDAO.listar();
        request.setAttribute("listaCategorias", categorias);
    }

    private void guardarProducto(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        Producto p = construirDesdeRequest(request, 0);
        dao.insertar(p);
        registrarHistorial(sesion, "Registro de Producto: " + p.getCodigo() + " - " + p.getDescripcion());
        response.sendRedirect(request.getContextPath() + "/productos?exito=" + codificar("Producto registrado correctamente."));
    }

    private void actualizarProducto(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Producto p = construirDesdeRequest(request, id);
        dao.actualizar(p);
        registrarHistorial(sesion, "Actualización de Producto: " + p.getCodigo());
        response.sendRedirect(request.getContextPath() + "/productos?exito=" + codificar("Producto actualizado correctamente."));
    }

    private Producto construirDesdeRequest(HttpServletRequest request, int id) {
        String codigo = limpiar(request.getParameter("codigo"));
        String descripcion = limpiar(request.getParameter("descripcion"));
        int idCategoria = Integer.parseInt(request.getParameter("idCategoria"));
        double precioCompra = Double.parseDouble(request.getParameter("precioCompra"));
        double precioVenta = Double.parseDouble(request.getParameter("precioVenta"));
        int cantidad = Integer.parseInt(request.getParameter("cantidad"));
        String vendStr = request.getParameter("unidadesVendidas");
        int unidadesVendidas = (vendStr != null && !vendStr.isBlank()) ? Integer.parseInt(vendStr.trim()) : 0;
        boolean activo = request.getParameter("activo") != null;

        if (codigo.isEmpty() || descripcion.isEmpty() || idCategoria <= 0) {
            throw new IllegalArgumentException("Código, descripción y categoría son obligatorios.");
        }
        if (precioCompra < 0 || precioVenta < 0 || cantidad < 0 || unidadesVendidas < 0) {
            throw new IllegalArgumentException("Precios, existencias y ventas no pueden ser negativos.");
        }
        Producto p = new Producto(id, codigo, descripcion, idCategoria, precioCompra, precioVenta, cantidad, activo);
        p.setUnidadesVendidas(unidadesVendidas);
        return p;
    }

    private String limpiar(String s) {
        return s == null ? "" : s.trim();
    }

    private String codificar(String mensaje) {
        return URLEncoder.encode(mensaje, StandardCharsets.UTF_8);
    }

    private boolean esAdministrador(HttpSession sesion) {
        if (sesion != null && sesion.getAttribute("usuario") instanceof Usuario u) {
            return "Administrador".equalsIgnoreCase(u.getNombreRol());
        }
        return false;
    }

    private void registrarHistorial(HttpSession sesion, String accion) {
        HistorialOperaciones h = (HistorialOperaciones) sesion.getAttribute("historial");
        if (h != null) {
            h.registrarAccion(accion);
        }
    }
}
