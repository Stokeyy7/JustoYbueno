package com.sysventas.javasysweb_.model;

public class UnidadMedida {
    private int idUnidadMedida;
    private String nombre;
    private String simbolo;
    private String unidadBase;
    private double valorEquivalente;
    private boolean activo;

    public UnidadMedida() {
        this.activo = true;
    }

    public UnidadMedida(int idUnidadMedida, String nombre, String simbolo,
                        String unidadBase, double valorEquivalente, boolean activo) {
        this.idUnidadMedida = idUnidadMedida;
        this.nombre = nombre;
        this.simbolo = simbolo;
        this.unidadBase = unidadBase;
        this.valorEquivalente = valorEquivalente;
        this.activo = activo;
    }

    public int getIdUnidadMedida() {
        return idUnidadMedida;
    }

    public void setIdUnidadMedida(int idUnidadMedida) {
        this.idUnidadMedida = idUnidadMedida;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getSimbolo() {
        return simbolo;
    }

    public void setSimbolo(String simbolo) {
        this.simbolo = simbolo;
    }

    public String getUnidadBase() {
        return unidadBase;
    }

    public void setUnidadBase(String unidadBase) {
        this.unidadBase = unidadBase;
    }

    public double getValorEquivalente() {
        return valorEquivalente;
    }

    public void setValorEquivalente(double valorEquivalente) {
        this.valorEquivalente = valorEquivalente;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}
