package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.model.HistorialOperaciones;
import com.sysventas.javasysweb_.model.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/inicio")
public class InicioServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession sesion = request.getSession(false);
        Usuario usuario = (Usuario) sesion.getAttribute("usuario");

        if (sesion.getAttribute("historial") == null) {
            HistorialOperaciones historial = new HistorialOperaciones();
            historial.registrarAccion("Inicio de sesión de " + usuario.getNombreUsuario()
                    + " (" + usuario.getNombreRol() + ")");
            sesion.setAttribute("historial", historial);
        }

        request.getRequestDispatcher("/WEB-INF/vistas/menuPrincipal.jsp").forward(request, response);
    }
}
