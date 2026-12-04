package com.sysventas.javasysweb_.model;

/**
 * Representa un cliente registrado en la tienda.
 */
public class Cliente extends Persona {
    private String tipoDocumento;
    private String numeroDocumento;
    private String telefono;
    private String email;
    private String direccion;
    private int idProductoFavorito;
    private String codigoProductoFavorito;
    private String nombreProductoFavorito;

    public Cliente() {
        super();
    }

    public Cliente(int idCliente, String nombreCompleto, String tipoDocumento,
                   String numeroDocumento, String telefono, String email,
                   String direccion, boolean activo) {
        super(idCliente, nombreCompleto, activo);
        this.tipoDocumento = limpiarTexto(tipoDocumento);
        this.numeroDocumento = limpiarTexto(numeroDocumento);
        this.telefono = limpiarTexto(telefono);
        this.email = limpiarTexto(email);
        this.direccion = limpiarTexto(direccion);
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
        this.tipoDocumento = limpiarTexto(tipoDocumento);
    }

    public String getNumeroDocumento() {
        return numeroDocumento;
    }

    public void setNumeroDocumento(String numeroDocumento) {
        this.numeroDocumento = limpiarTexto(numeroDocumento);
    }

    public String getTelefono() {
        return telefono;
    }

    public void setTelefono(String telefono) {
        this.telefono = limpiarTexto(telefono);
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = limpiarTexto(email);
    }

    public String getDireccion() {
        return direccion;
    }

    public void setDireccion(String direccion) {
        this.direccion = limpiarTexto(direccion);
    }

    public int getIdProductoFavorito() {
        return idProductoFavorito;
    }

    public void setIdProductoFavorito(int idProductoFavorito) {
        this.idProductoFavorito = idProductoFavorito;
    }

    public String getCodigoProductoFavorito() {
        return codigoProductoFavorito;
    }

    public void setCodigoProductoFavorito(String codigoProductoFavorito) {
        this.codigoProductoFavorito = limpiarTexto(codigoProductoFavorito);
    }

    public String getNombreProductoFavorito() {
        return nombreProductoFavorito;
    }

    public void setNombreProductoFavorito(String nombreProductoFavorito) {
        this.nombreProductoFavorito = limpiarTexto(nombreProductoFavorito);
    }

    @Override
    public String getIdentificadorPrincipal() {
        return "Cliente: " + this.nombreCompleto + " [" + this.tipoDocumento + ": " + this.numeroDocumento + " - " + estadoTexto() + "]";
    }

    @Override
    public boolean validar() {
        return nombreCompleto != null && !nombreCompleto.isBlank()
                && tipoDocumento != null && !tipoDocumento.isBlank()
                && numeroDocumento != null && !numeroDocumento.isBlank();
    }
}
