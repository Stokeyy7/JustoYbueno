package com.sysventas.javasysweb_.controlador;

import com.sysventas.javasysweb_.model.Usuario;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Filtro centralizado de seguridad para las rutas protegidas del sistema.
 * Verifica que el usuario tenga una sesión válida y que haya cambiado
 * su contraseña temporal si ResetearClave está activo.
 */
@WebFilter(urlPatterns = {
        "/inicio", "/unidades", "/categorias", "/productos", "/clientes"
})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");

        HttpSession sesion = request.getSession(false);
        if (sesion == null || !(sesion.getAttribute("usuario") instanceof Usuario)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Usuario usuario = (Usuario) sesion.getAttribute("usuario");
        if (usuario.isResetearClave()) {
            response.sendRedirect(request.getContextPath() + "/cambiarClave");
            return;
        }

        chain.doFilter(request, response);
    }
}
