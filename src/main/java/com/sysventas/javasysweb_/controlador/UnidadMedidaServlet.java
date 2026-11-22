package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.UnidadMedidaDAO;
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

@WebServlet("/unidades")
public class UnidadMedidaServlet extends HttpServlet {
    private final UnidadMedidaDAO dao = new UnidadMedidaDAO();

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
                    request.getRequestDispatcher("/WEB-INF/vistas/unidades/formulario.jsp").forward(request, response);
                    break;

                case "editar":
                    int idEditar = Integer.parseInt(request.getParameter("id"));
                    UnidadMedida unidad = dao.obtenerPorId(idEditar);
                    request.setAttribute("unidad", unidad);
                    request.getRequestDispatcher("/WEB-INF/vistas/unidades/formulario.jsp").forward(request, response);
                    break;

                case "guardar":
                    guardarUnidad(request, response, sesion);
                    break;

                case "actualizar":
                    actualizarUnidad(request, response, sesion);
                    break;

                case "cambiarEstado":
                    int idEstado = Integer.parseInt(request.getParameter("id"));
                    dao.cambiarEstado(idEstado);
                    registrarHistorial(sesion, "Cambio de estado en Unidad de Medida ID: " + idEstado);
                    response.sendRedirect(request.getContextPath() + "/unidades?exito=Estado modificado");
                    break;

                case "listar":
                default:
                    List<UnidadMedida> lista = dao.listar();
                    request.setAttribute("listaUnidades", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/unidades/listar.jsp").forward(request, response);
                    break;
            }
        } catch (SQLException e) {
            getServletContext().log("Error en UnidadMedidaServlet", e);
            request.setAttribute("error", "Error en base de datos: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/vistas/unidades/listar.jsp").forward(request, response);
        }
    }

    private void guardarUnidad(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        String nombre = request.getParameter("nombre");
        String simbolo = request.getParameter("simbolo");
        String unidadBase = request.getParameter("unidadBase");
        double valorEquivalente = Double.parseDouble(request.getParameter("valorEquivalente"));
        boolean activo = request.getParameter("activo") != null;

        UnidadMedida u = new UnidadMedida(0, nombre, simbolo, unidadBase, valorEquivalente, activo);
        dao.insertar(u);
        registrarHistorial(sesion, "Registro de Unidad de Medida: " + nombre);
        response.sendRedirect(request.getContextPath() + "/unidades?exito=Unidad registrada correctamente");
    }

    private void actualizarUnidad(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String nombre = request.getParameter("nombre");
        String simbolo = request.getParameter("simbolo");
        String unidadBase = request.getParameter("unidadBase");
        double valorEquivalente = Double.parseDouble(request.getParameter("valorEquivalente"));
        boolean activo = request.getParameter("activo") != null;

        UnidadMedida u = new UnidadMedida(id, nombre, simbolo, unidadBase, valorEquivalente, activo);
        dao.actualizar(u);
        registrarHistorial(sesion, "Actualización de Unidad de Medida: " + nombre);
        response.sendRedirect(request.getContextPath() + "/unidades?exito=Unidad actualizada correctamente");
    }

    private void registrarHistorial(HttpSession sesion, String accion) {
        HistorialOperaciones h = (HistorialOperaciones) sesion.getAttribute("historial");
        if (h != null) {
            h.registrarAccion(accion);
        }
    }
}
