<%-- Este archivo no tendrá el diseño del formulario; su única función será dirigir al usuario a /login --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<% response.sendRedirect(request.getContextPath() + "/login"); %>

