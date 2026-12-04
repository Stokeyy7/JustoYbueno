package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.ICRUD;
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
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/unidades")
public class UnidadMedidaServlet extends HttpServlet {
    private final ICRUD<UnidadMedida> dao = new UnidadMedidaDAO();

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
                    request.getRequestDispatcher("/WEB-INF/vistas/unidades/formulario.jsp").forward(request, response);
                    break;

                case "editar":
                    int idEditar = Integer.parseInt(request.getParameter("id"));
                    UnidadMedida unidad = dao.obtenerPorId(idEditar);
                    if (unidad == null) {
                        response.sendRedirect(request.getContextPath() + "/unidades?error=" + codificar("Unidad de medida no encontrada."));
                        return;
                    }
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
                    if (!esAdministrador(sesion)) {
                        response.sendRedirect(request.getContextPath() + "/unidades?error=" + codificar("Solo el Administrador puede activar o desactivar unidades."));
                        return;
                    }
                    int idEstado = Integer.parseInt(request.getParameter("id"));
                    dao.cambiarEstado(idEstado);
                    registrarHistorial(sesion, "Cambio de estado en Unidad de Medida ID: " + idEstado);
                    response.sendRedirect(request.getContextPath() + "/unidades?exito=" + codificar("Estado modificado correctamente."));
                    break;

                case "listar":
                default:
                    List<UnidadMedida> lista = dao.listar();
                    request.setAttribute("listaUnidades", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/unidades/listar.jsp").forward(request, response);
                    break;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/unidades?error=" + codificar("Verifique que los valores numéricos sean válidos."));
        } catch (IllegalArgumentException e) {
            response.sendRedirect(request.getContextPath() + "/unidades?error=" + codificar(e.getMessage()));
        } catch (SQLException e) {
            getServletContext().log("Error en UnidadMedidaServlet", e);
            request.setAttribute("error", "Error en base de datos: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/vistas/unidades/listar.jsp").forward(request, response);
        }
    }

    private void guardarUnidad(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        UnidadMedida u = construirDesdeRequest(request, 0);
        dao.insertar(u);
        registrarHistorial(sesion, "Registro de Unidad de Medida: " + u.getNombre());
        response.sendRedirect(request.getContextPath() + "/unidades?exito=" + codificar("Unidad registrada correctamente."));
    }

    private void actualizarUnidad(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        UnidadMedida u = construirDesdeRequest(request, id);
        dao.actualizar(u);
        registrarHistorial(sesion, "Actualización de Unidad de Medida: " + u.getNombre());
        response.sendRedirect(request.getContextPath() + "/unidades?exito=" + codificar("Unidad actualizada correctamente."));
    }

    private UnidadMedida construirDesdeRequest(HttpServletRequest request, int id) {
        String nombre = limpiar(request.getParameter("nombre"));
        String simbolo = limpiar(request.getParameter("simbolo"));
        String unidadBase = limpiar(request.getParameter("unidadBase"));
        double valorEquivalente = Double.parseDouble(request.getParameter("valorEquivalente"));
        boolean activo = request.getParameter("activo") != null;

        if (nombre.isEmpty() || simbolo.isEmpty() || unidadBase.isEmpty() || valorEquivalente <= 0) {
            throw new IllegalArgumentException("Complete todos los campos y verifique que el valor equivalente sea mayor a 0.");
        }
        return new UnidadMedida(id, nombre, simbolo, unidadBase, valorEquivalente, activo);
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
