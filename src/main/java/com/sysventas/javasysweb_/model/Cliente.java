package com.sysventas.javasysweb_.model;

/**
 * Modelo Cliente que hereda de Persona.
 * Demuestra herencia, polimorfismo y reutilización de código.
 */
public class Cliente extends Persona {
    private String tipoDocumento;
    private String numeroDocumento;
    private String telefono;
    private String email;
    private String direccion;

    public Cliente() {
        super();
    }

    public Cliente(int idCliente, String nombreCompleto, String tipoDocumento,
                   String numeroDocumento, String telefono, String email,
                   String direccion, boolean activo) {
        super(idCliente, nombreCompleto, activo);
        this.tipoDocumento = tipoDocumento;
        this.numeroDocumento = numeroDocumento;
        this.telefono = telefono;
        this.email = email;
        this.direccion = direccion;
    }

    public int getIdCliente() {
        return getId();
    }

    public void setIdCliente(int idCliente) {
        setId(idCliente);
    }

    public String getTipoDocumento() {
        return tipoDocumento;
    }

    public void setTipoDocumento(String tipoDocumento) {
        this.tipoDocumento = tipoDocumento;
    }

    public String getNumeroDocumento() {
        return numeroDocumento;
    }

    public void setNumeroDocumento(String numeroDocumento) {
        this.numeroDocumento = numeroDocumento;
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = telefono;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getDireccion() {
        return direccion;
    }

    public void setDireccion(String direccion) {
        this.direccion = direccion;
    }

    @Override
    public String getIdentificadorPrincipal() {
        return "Cliente: " + this.nombreCompleto + " [" + this.tipoDocumento + ": " + this.numeroDocumento + "]";
    }
}
