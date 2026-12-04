package com.sysventas.javasysweb_.model;

/**
 * Clase base abstracta para los perfiles de personas del sistema.
 */
public abstract class Persona {
    public static final String NOMBRE_SISTEMA = "Justo & Bueno | Inventario";

    protected int id;
    protected String nombreCompleto;
    protected boolean activo;

    public Persona() {
        this.activo = true;
    }

    public Persona(int id, String nombreCompleto, boolean activo) {
        this.id = id;
        this.nombreCompleto = limpiarTexto(nombreCompleto);
        this.activo = activo;
    }

    protected final String limpiarTexto(String texto) {
        return texto == null ? "" : texto.trim();
    }

    // Acceso por defecto (package-private) para uso interno del paquete model
    String estadoTexto() {
        return activo ? "Activo" : "Inactivo";
    }

    public final String obtenerAuditoriaBase() {
        return NOMBRE_SISTEMA + " | ID: " + id + " | Estado: " + estadoTexto();
    }

    public abstract String getIdentificadorPrincipal();

    public abstract boolean validar();

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getNombreCompleto() {
        return nombreCompleto;
    }

    public void setNombreCompleto(String nombreCompleto) {
        this.nombreCompleto = limpiarTexto(nombreCompleto);
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}
