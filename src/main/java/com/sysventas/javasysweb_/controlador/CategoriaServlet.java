package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.CategoriaDAO;
import com.sysventas.javasysweb_.dao.ICRUD;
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
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/categorias")
public class CategoriaServlet extends HttpServlet {
    private final ICRUD<Categoria> dao = new CategoriaDAO();
    private final ICRUD<UnidadMedida> unidadDAO = new UnidadMedidaDAO();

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
                    cargarUnidades(request);
                    request.getRequestDispatcher("/WEB-INF/vistas/categorias/formulario.jsp").forward(request, response);
                    break;

                case "editar":
                    int idEditar = Integer.parseInt(request.getParameter("id"));
                    Categoria cat = dao.obtenerPorId(idEditar);
                    if (cat == null) {
                        response.sendRedirect(request.getContextPath() + "/categorias?error=" + codificar("Categoría no encontrada."));
                        return;
                    }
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
                    if (!esAdministrador(sesion)) {
                        response.sendRedirect(request.getContextPath() + "/categorias?error=" + codificar("Solo el Administrador puede activar o desactivar categorías."));
                        return;
                    }
                    int idEstado = Integer.parseInt(request.getParameter("id"));
                    dao.cambiarEstado(idEstado);
                    registrarHistorial(sesion, "Cambio de estado en Categoría ID: " + idEstado);
                    response.sendRedirect(request.getContextPath() + "/categorias?exito=" + codificar("Estado modificado correctamente."));
                    break;

                case "listar":
                default:
                    List<Categoria> lista = dao.listar();
                    request.setAttribute("listaCategorias", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/categorias/listar.jsp").forward(request, response);
                    break;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/categorias?error=" + codificar("Debe seleccionar una unidad de medida válida."));
        } catch (IllegalArgumentException e) {
            response.sendRedirect(request.getContextPath() + "/categorias?error=" + codificar(e.getMessage()));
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
        Categoria c = construirDesdeRequest(request, 0);
        dao.insertar(c);
        registrarHistorial(sesion, "Registro de Categoría: " + c.getNombre());
        response.sendRedirect(request.getContextPath() + "/categorias?exito=" + codificar("Categoría registrada correctamente."));
    }

    private void actualizarCategoria(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Categoria c = construirDesdeRequest(request, id);
        dao.actualizar(c);
        registrarHistorial(sesion, "Actualización de Categoría: " + c.getNombre());
        response.sendRedirect(request.getContextPath() + "/categorias?exito=" + codificar("Categoría actualizada correctamente."));
    }

    private Categoria construirDesdeRequest(HttpServletRequest request, int id) {
        String nombre = request.getParameter("nombre") == null ? "" : request.getParameter("nombre").trim();
        int idUnidadMedida = Integer.parseInt(request.getParameter("idUnidadMedida"));
        boolean activo = request.getParameter("activo") != null;

        if (nombre.isEmpty() || idUnidadMedida <= 0) {
            throw new IllegalArgumentException("El nombre y la unidad de medida son obligatorios.");
        }
        return new Categoria(id, nombre, idUnidadMedida, activo);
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
