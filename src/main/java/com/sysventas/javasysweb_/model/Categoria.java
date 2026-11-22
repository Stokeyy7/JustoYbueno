package com.sysventas.javasysweb_.model;

public class Categoria {
    private int idCategoria;
    private String nombre;
    private int idUnidadMedida;
    private String nombreUnidadMedida;
    private boolean activo;

    public Categoria() {
        this.activo = true;
    }

    public Categoria(int idCategoria, String nombre, int idUnidadMedida, boolean activo) {
        this.idCategoria = idCategoria;
        this.nombre = nombre;
        this.idUnidadMedida = idUnidadMedida;
        this.activo = activo;
    }

    public Categoria(int idCategoria, String nombre, int idUnidadMedida, String nombreUnidadMedida, boolean activo) {
        this.idCategoria = idCategoria;
        this.nombre = nombre;
        this.idUnidadMedida = idUnidadMedida;
        this.nombreUnidadMedida = nombreUnidadMedida;
        this.activo = activo;
    }

    public int getIdCategoria() {
        return idCategoria;
    }

    public void setIdCategoria(int idCategoria) {
        this.idCategoria = idCategoria;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public int getIdUnidadMedida() {
        return idUnidadMedida;
    }

    public void setIdUnidadMedida(int idUnidadMedida) {
        this.idUnidadMedida = idUnidadMedida;
    }

    public String getNombreUnidadMedida() {
        return nombreUnidadMedida;
    }

    public void setNombreUnidadMedida(String nombreUnidadMedida) {
        this.nombreUnidadMedida = nombreUnidadMedida;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}
