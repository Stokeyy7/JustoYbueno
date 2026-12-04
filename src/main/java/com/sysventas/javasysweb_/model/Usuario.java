package com.sysventas.javasysweb_.model;

/**
 * Representa un usuario autenticado del sistema.
 */
public class Usuario extends Persona {
    private int idRol;
    private String nombreRol;
    private String nombreUsuario;
    private boolean resetearClave;

    public Usuario() {
        super();
    }

    public Usuario(int idUsuario, int idRol, String nombreRol,
                   String nombreCompleto, String nombreUsuario,
                   boolean resetearClave, boolean activo) {
        super(idUsuario, nombreCompleto, activo);
        this.idRol = idRol;
        this.nombreRol = limpiarTexto(nombreRol);
        this.nombreUsuario = limpiarTexto(nombreUsuario);
        this.resetearClave = resetearClave;
    }

    public int getIdUsuario() {
        return getId();
    }

    public void setIdUsuario(int idUsuario) {
        setId(idUsuario);
    }

    public int getIdRol() {
        return idRol;
    }

    public void setIdRol(int idRol) {
        this.idRol = idRol;
    }

    public String getNombreRol() {
        return nombreRol;
    }

    public void setNombreRol(String nombreRol) {
        this.nombreRol = limpiarTexto(nombreRol);
    }

    public String getNombreUsuario() {
        return nombreUsuario;
    }

    public void setNombreUsuario(String nombreUsuario) {
        this.nombreUsuario = limpiarTexto(nombreUsuario);
    }

    public boolean isResetearClave() {
        return resetearClave;
    }

    public void setResetearClave(boolean resetearClave) {
        this.resetearClave = resetearClave;
    }

    @Override
    public String getIdentificadorPrincipal() {
        return "Usuario: " + this.nombreUsuario + " (" + this.nombreRol + " - " + estadoTexto() + ")";
    }

    @Override
    public boolean validar() {
        return nombreCompleto != null && !nombreCompleto.isBlank()
                && nombreUsuario != null && !nombreUsuario.isBlank()
                && idRol > 0;
    }

    @Override
    public String toString() {
        return "Usuario{" +
                "id=" + id +
                ", nombreUsuario='" + nombreUsuario + '\'' +
                ", nombreCompleto='" + nombreCompleto + '\'' +
                ", nombreRol='" + nombreRol + '\'' +
                ", activo=" + activo +
                '}';
    }
}
