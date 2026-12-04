package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.ClienteDAO;
import com.sysventas.javasysweb_.dao.ICRUD;
import com.sysventas.javasysweb_.dao.ProductoDAO;
import com.sysventas.javasysweb_.model.Cliente;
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

@WebServlet("/clientes")
public class ClienteServlet extends HttpServlet {
    private final ICRUD<Cliente> dao = new ClienteDAO();
    private final ICRUD<Producto> productoDAO = new ProductoDAO();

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

        if (!esAdministrador(sesion)) {
            request.getRequestDispatcher("/WEB-INF/vistas/accesoDenegado.jsp").forward(request, response);
            return;
        }

        String accion = request.getParameter("accion");
        if (accion == null || accion.isBlank()) {
            accion = "listar";
        }

        try {
            switch (accion) {
                case "nuevo":
                    cargarProductos(request);
                    request.getRequestDispatcher("/WEB-INF/vistas/clientes/formulario.jsp").forward(request, response);
                    break;

                case "editar":
                    int idEditar = Integer.parseInt(request.getParameter("id"));
                    Cliente cli = dao.obtenerPorId(idEditar);
                    if (cli == null) {
                        response.sendRedirect(request.getContextPath() + "/clientes?error=" + codificar("Cliente no encontrado."));
                        return;
                    }
                    request.setAttribute("cliente", cli);
                    cargarProductos(request);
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
                    response.sendRedirect(request.getContextPath() + "/clientes?exito=" + codificar("Estado modificado correctamente."));
                    break;

                case "listar":
                default:
                    List<Cliente> lista = dao.listar();
                    request.setAttribute("listaClientes", lista);
                    request.getRequestDispatcher("/WEB-INF/vistas/clientes/listar.jsp").forward(request, response);
                    break;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/clientes?error=" + codificar("Identificador de cliente inválido."));
        } catch (IllegalArgumentException e) {
            response.sendRedirect(request.getContextPath() + "/clientes?error=" + codificar(e.getMessage()));
        } catch (SQLException e) {
            getServletContext().log("Error en ClienteServlet", e);
            String msg = e.getMessage() != null && e.getMessage().contains("UNIQUE")
                    ? "Ya existe un cliente registrado con ese número de documento."
                    : "Error en base de datos: " + e.getMessage();
            response.sendRedirect(request.getContextPath() + "/clientes?error=" + codificar(msg));
        }
    }

    private void cargarProductos(HttpServletRequest request) throws SQLException {
        List<Producto> productos = productoDAO.listar();
        request.setAttribute("listaProductos", productos);
    }

    private void guardarCliente(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        Cliente c = construirDesdeRequest(request, 0);
        dao.insertar(c);
        registrarHistorial(sesion, "Registro de Cliente: " + c.getNombreCompleto());
        response.sendRedirect(request.getContextPath() + "/clientes?exito=" + codificar("Cliente registrado correctamente."));
    }

    private void actualizarCliente(HttpServletRequest request, HttpServletResponse response, HttpSession sesion)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Cliente c = construirDesdeRequest(request, id);
        dao.actualizar(c);
        registrarHistorial(sesion, "Actualización de Cliente: " + c.getNombreCompleto());
        response.sendRedirect(request.getContextPath() + "/clientes?exito=" + codificar("Cliente actualizado correctamente."));
    }

    private Cliente construirDesdeRequest(HttpServletRequest request, int id) {
        String nombreCompleto = request.getParameter("nombreCompleto");
        String tipoDocumento = request.getParameter("tipoDocumento");
        String numeroDocumento = request.getParameter("numeroDocumento");
        String telefono = request.getParameter("telefono");
        String email = request.getParameter("email");
        String direccion = request.getParameter("direccion");
        String prodFavStr = request.getParameter("idProductoFavorito");
        int idProductoFavorito = (prodFavStr != null && !prodFavStr.isBlank()) ? Integer.parseInt(prodFavStr.trim()) : 0;
        boolean activo = request.getParameter("activo") != null;

        Cliente c = new Cliente(id, nombreCompleto, tipoDocumento, numeroDocumento, telefono, email, direccion, activo);
        c.setIdProductoFavorito(idProductoFavorito);
        if (!c.validar()) {
            throw new IllegalArgumentException("Nombre completo, tipo y número de documento son obligatorios.");
        }
        return c;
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
