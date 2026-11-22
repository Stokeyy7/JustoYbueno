package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.dao.AutenticacionDAO;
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

@WebServlet("/cambiarClave")
public class CambioClaveServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setHeader("Cache-Control", "no-store");
        HttpSession sesion = request.getSession(false);

        if (sesion == null || !(sesion.getAttribute("usuario") instanceof Usuario)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        request.getRequestDispatcher("/WEB-INF/vistas/cambioClave.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setHeader("Cache-Control", "no-store");

        HttpSession sesion = request.getSession(false);
        if (sesion == null || !(sesion.getAttribute("usuario") instanceof Usuario)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Usuario usuario = (Usuario) sesion.getAttribute("usuario");
        String claveActual = request.getParameter("claveActual");
        String nuevaClave = request.getParameter("nuevaClave");
        String confirmarClave = request.getParameter("confirmarClave");

        if (claveActual == null || claveActual.isBlank() ||
            nuevaClave == null || nuevaClave.isBlank() ||
            confirmarClave == null || confirmarClave.isBlank()) {
            request.setAttribute("error", "Todos los campos de contraseña son obligatorios.");
            request.getRequestDispatcher("/WEB-INF/vistas/cambioClave.jsp").forward(request, response);
            return;
        }

        if (!nuevaClave.equals(confirmarClave)) {
            request.setAttribute("error", "La nueva contraseña y su confirmación no coinciden.");
            request.getRequestDispatcher("/WEB-INF/vistas/cambioClave.jsp").forward(request, response);
            return;
        }

        if (nuevaClave.length() < 6) {
            request.setAttribute("error", "La nueva contraseña debe tener al menos 6 caracteres.");
            request.getRequestDispatcher("/WEB-INF/vistas/cambioClave.jsp").forward(request, response);
            return;
        }

        try {
            AutenticacionDAO dao = new AutenticacionDAO();
            // Verificar contraseña actual
            Usuario authCheck = dao.autenticar(usuario.getNombreUsuario(), claveActual);
            if (authCheck == null) {
                request.setAttribute("error", "La contraseña actual no es correcta.");
                request.getRequestDispatcher("/WEB-INF/vistas/cambioClave.jsp").forward(request, response);
                return;
            }

            boolean cambiada = dao.cambiarClave(usuario.getIdUsuario(), nuevaClave);
            if (cambiada) {
                usuario.setResetearClave(false);
                sesion.setAttribute("usuario", usuario);

                HistorialOperaciones historial = (HistorialOperaciones) sesion.getAttribute("historial");
                if (historial == null) {
                    historial = new HistorialOperaciones();
                    sesion.setAttribute("historial", historial);
                }
                historial.registrarAccion("Contraseña actualizada con éxito para " + usuario.getNombreUsuario());

                response.sendRedirect(request.getContextPath() + "/inicio?claveActualizada=1");
            } else {
                request.setAttribute("error", "No se pudo actualizar la contraseña. Intente de nuevo.");
                request.getRequestDispatcher("/WEB-INF/vistas/cambioClave.jsp").forward(request, response);
            }

        } catch (SQLException e) {
            getServletContext().log("Error al cambiar contraseña", e);
            request.setAttribute("error", "Error de base de datos al cambiar la contraseña.");
            request.getRequestDispatcher("/WEB-INF/vistas/cambioClave.jsp").forward(request, response);
        }
    }
}
