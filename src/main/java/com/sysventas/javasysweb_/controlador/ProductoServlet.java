package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CategoriaDAO;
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
import java.sql.SQLException;
import java.util.List;

@WebServlet("/productos")
public class ProductoServlet extends HttpServlet {
    private final ProductoDAO dao = new ProductoDAO();
    private final CategoriaDAO categoriaDAO = new CategoriaDAO();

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
        response.setHeader("Cache-Control", "no-store");

        HttpSession sesion = request.getSession(false);
        if (sesion == null || !(sesion.getAttribute("usuario") instanceof Usuario)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Usuario u = (Usuario) sesion.getAttribute("usuario");
        if (u.isResetearClave()) {
            response.sendRedirect(request.getContextPath() + "/cambiarClave");
            return;
        }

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
                    int idEstado = Integer.parseInt(request.getParameter("id"));
                    dao.cambiarEstado(idEstado);
                    registrarHistorial(sesion, "Cambio de estado en Producto ID: " + idEstado);
                    response.sendRedirect(request.getContextPath() + "/productos?exito=Estado modificado");
                    break;

                case "listar":
                default:
                    List<Producto> lista = dao.listar();
                    request.setAttribute("listaProductos", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/productos/listar.jsp").forward(request, response);
                    break;
            }
        } catch (SQLException e) {
            getServletContext().log("Error en ProductoServlet", e);
            request.setAttribute("error", "Error en base de datos: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/vistas/productos/listar.jsp").forward(request, response);
        }
    }

    private void cargarCategorias(HttpServletRequest request) throws SQLException {
        List<Categoria> categorias = categoriaDAO.listar();
        request.setAttribute("listaCategorias", categorias);
    }

    private void guardarProducto(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        String codigo = request.getParameter("codigo");
        String descripcion = request.getParameter("descripcion");
        int idCategoria = Integer.parseInt(request.getParameter("idCategoria"));
        double precioCompra = Double.parseDouble(request.getParameter("precioCompra"));
        double precioVenta = Double.parseDouble(request.getParameter("precioVenta"));
        int cantidad = Integer.parseInt(request.getParameter("cantidad"));
        boolean activo = request.getParameter("activo") != null;

        Producto p = new Producto(0, codigo, descripcion, idCategoria, precioCompra, precioVenta, cantidad, activo);
        dao.insertar(p);
        registrarHistorial(sesion, "Registro de Producto: " + codigo + " - " + descripcion);
        response.sendRedirect(request.getContextPath() + "/productos?exito=Producto registrado correctamente");
    }

    private void actualizarProducto(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String codigo = request.getParameter("codigo");
        String descripcion = request.getParameter("descripcion");
        int idCategoria = Integer.parseInt(request.getParameter("idCategoria"));
        double precioCompra = Double.parseDouble(request.getParameter("precioCompra"));
        double precioVenta = Double.parseDouble(request.getParameter("precioVenta"));
        int cantidad = Integer.parseInt(request.getParameter("cantidad"));
        boolean activo = request.getParameter("activo") != null;

        Producto p = new Producto(id, codigo, descripcion, idCategoria, precioCompra, precioVenta, cantidad, activo);
        dao.actualizar(p);
        registrarHistorial(sesion, "Actualización de Producto: " + codigo);
        response.sendRedirect(request.getContextPath() + "/productos?exito=Producto actualizado correctamente");
    }

    private void registrarHistorial(HttpSession sesion, String accion) {
        HistorialOperaciones h = (HistorialOperaciones) sesion.getAttribute("historial");
        if (h != null) {
            h.registrarAccion(accion);
        }
    }
}
