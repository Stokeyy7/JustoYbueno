package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CategoriaDAO;
import com.sysventas.javasysweb_.dao.UnidadMedidaDAO;
import com.sysventas.javasysweb_.model.Categoria;
import com.sysventas.javasysweb_.model.HistorialOperaciones;
import com.sysventas.javasysweb_.model.UnidadMedida;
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

@WebServlet("/categorias")
public class CategoriaServlet extends HttpServlet {
    private final CategoriaDAO dao = new CategoriaDAO();
    private final UnidadMedidaDAO unidadDAO = new UnidadMedidaDAO();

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
                    cargarUnidades(request);
                    request.getRequestDispatcher("/WEB-INF/vistas/categorias/formulario.jsp").forward(request, response);
                    break;

                case "editar":
                    int idEditar = Integer.parseInt(request.getParameter("id"));
                    Categoria cat = dao.obtenerPorId(idEditar);
                    request.setAttribute("categoria", cat);
                    cargarUnidades(request);
                    request.getRequestDispatcher("/WEB-INF/vistas/categorias/formulario.jsp").forward(request, response);
                    break;

                case "guardar":
                    guardarCategoria(request, response, sesion);
                    break;

                case "actualizar":
                    actualizarCategoria(request, response, sesion);
                    break;

                case "cambiarEstado":
                    int idEstado = Integer.parseInt(request.getParameter("id"));
                    dao.cambiarEstado(idEstado);
                    registrarHistorial(sesion, "Cambio de estado en Categoría ID: " + idEstado);
                    response.sendRedirect(request.getContextPath() + "/categorias?exito=Estado modificado");
                    break;

                case "listar":
                default:
                    List<Categoria> lista = dao.listar();
                    request.setAttribute("listaCategorias", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/categorias/listar.jsp").forward(request, response);
                    break;
            }
        } catch (SQLException e) {
            getServletContext().log("Error en CategoriaServlet", e);
            request.setAttribute("error", "Error en base de datos: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/vistas/categorias/listar.jsp").forward(request, response);
        }
    }

    private void cargarUnidades(HttpServletRequest request) throws SQLException {
        List<UnidadMedida> unidades = unidadDAO.listar();
        request.setAttribute("listaUnidades", unidades);
    }

    private void guardarCategoria(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        String nombre = request.getParameter("nombre");
        int idUnidadMedida = Integer.parseInt(request.getParameter("idUnidadMedida"));
        boolean activo = request.getParameter("activo") != null;

        Categoria c = new Categoria(0, nombre, idUnidadMedida, activo);
        dao.insertar(c);
        registrarHistorial(sesion, "Registro de Categoría: " + nombre);
        response.sendRedirect(request.getContextPath() + "/categorias?exito=Categoría registrada correctamente");
    }

    private void actualizarCategoria(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String nombre = request.getParameter("nombre");
        int idUnidadMedida = Integer.parseInt(request.getParameter("idUnidadMedida"));
        boolean activo = request.getParameter("activo") != null;

        Categoria c = new Categoria(id, nombre, idUnidadMedida, activo);
        dao.actualizar(c);
        registrarHistorial(sesion, "Actualización de Categoría: " + nombre);
        response.sendRedirect(request.getContextPath() + "/categorias?exito=Categoría actualizada correctamente");
    }

    private void registrarHistorial(HttpSession sesion, String accion) {
        HistorialOperaciones h = (HistorialOperaciones) sesion.getAttribute("historial");
        if (h != null) {
            h.registrarAccion(accion);
        }
    }
}
