package com.sysventas.javasysweb_.model;

/**
 * Modelo Usuario que hereda de Persona.
 * Demuestra:
 * - Herencia (extends Persona).
 * - Invocación del constructor padre con super(...).
 * - Sobreescritura (@Override).
 * - Encapsulamiento de atributos.
 */
public class Usuario extends Persona {
    private int idRol;
    private String nombreRol;
    private String nombreUsuario;
    private boolean resetearClave;

    // Constructor por defecto
    public Usuario() {
        super();
    }

    // Constructor completo con uso de super(...)
    public Usuario(int idUsuario, int idRol, String nombreRol,
                   String nombreCompleto, String nombreUsuario,
                   boolean resetearClave, boolean activo) {
        super(idUsuario, nombreCompleto, activo);
        this.idRol = idRol;
        this.nombreRol = nombreRol;
        this.nombreUsuario = nombreUsuario;
        this.resetearClave = resetearClave;
    }

    // Constructor de compatibilidad con la guía del facilitador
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
        this.nombreRol = nombreRol;
    }

    public String getNombreUsuario() {
        return nombreUsuario;
    }

    public void setNombreUsuario(String nombreUsuario) {
        this.nombreUsuario = nombreUsuario;
    }

    public boolean isResetearClave() {
        return resetearClave;
    }

    public void setResetearClave(boolean resetearClave) {
        this.resetearClave = resetearClave;
    }

    @Override
    public String getIdentificadorPrincipal() {
        return "Usuario: " + this.nombreUsuario + " (Rol: " + this.nombreRol + ")";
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
