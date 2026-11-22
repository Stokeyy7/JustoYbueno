package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.ClienteDAO;
import com.sysventas.javasysweb_.model.Cliente;
import com.sysventas.javasysweb_.model.HistorialOperaciones;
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

@WebServlet("/clientes")
public class ClienteServlet extends HttpServlet {
    private final ClienteDAO dao = new ClienteDAO();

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
                    request.getRequestDispatcher("/WEB-INF/vistas/clientes/formulario.jsp").forward(request, response);
                    break;

                case "editar":
                    int idEditar = Integer.parseInt(request.getParameter("id"));
                    Cliente cli = dao.obtenerPorId(idEditar);
                    request.setAttribute("cliente", cli);
                    request.getRequestDispatcher("/WEB-INF/vistas/clientes/formulario.jsp").forward(request, response);
                    break;

                case "guardar":
                    guardarCliente(request, response, sesion);
                    break;

                case "actualizar":
                    actualizarCliente(request, response, sesion);
                    break;

                case "cambiarEstado":
                    int idEstado = Integer.parseInt(request.getParameter("id"));
                    dao.cambiarEstado(idEstado);
                    registrarHistorial(sesion, "Cambio de estado en Cliente ID: " + idEstado);
                    response.sendRedirect(request.getContextPath() + "/clientes?exito=Estado modificado");
                    break;

                case "listar":
                default:
                    List<Cliente> lista = dao.listar();
                    request.setAttribute("listaClientes", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/clientes/listar.jsp").forward(request, response);
                    break;
            }
        } catch (SQLException e) {
            getServletContext().log("Error en ClienteServlet", e);
            request.setAttribute("error", "Error en base de datos: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/vistas/clientes/listar.jsp").forward(request, response);
        }
    }

    private void guardarCliente(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        String nombreCompleto = request.getParameter("nombreCompleto");
        String tipoDocumento = request.getParameter("tipoDocumento");
        String numeroDocumento = request.getParameter("numeroDocumento");
        String telefono = request.getParameter("telefono");
        String email = request.getParameter("email");
        String direccion = request.getParameter("direccion");
        boolean activo = request.getParameter("activo") != null;

        Cliente c = new Cliente(0, nombreCompleto, tipoDocumento, numeroDocumento, telefono, email, direccion, activo);
        dao.insertar(c);
        registrarHistorial(sesion, "Registro de Cliente: " + nombreCompleto);
        response.sendRedirect(request.getContextPath() + "/clientes?exito=Cliente registrado correctamente");
    }

    private void actualizarCliente(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String nombreCompleto = request.getParameter("nombreCompleto");
        String tipoDocumento = request.getParameter("tipoDocumento");
        String numeroDocumento = request.getParameter("numeroDocumento");
        String telefono = request.getParameter("telefono");
        String email = request.getParameter("email");
        String direccion = request.getParameter("direccion");
        boolean activo = request.getParameter("activo") != null;

        Cliente c = new Cliente(id, nombreCompleto, tipoDocumento, numeroDocumento, telefono, email, direccion, activo);
        dao.actualizar(c);
        registrarHistorial(sesion, "Actualización de Cliente: " + nombreCompleto);
        response.sendRedirect(request.getContextPath() + "/clientes?exito=Cliente actualizado correctamente");
    }

    private void registrarHistorial(HttpSession sesion, String accion) {
        HistorialOperaciones h = (HistorialOperaciones) sesion.getAttribute("historial");
        if (h != null) {
            h.registrarAccion(accion);
        }
    }
}
