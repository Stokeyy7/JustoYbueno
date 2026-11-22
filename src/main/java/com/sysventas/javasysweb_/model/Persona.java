package com.sysventas.javasysweb_.model;

/**
 * Clase abstracta Persona.
 * Demuestra:
 * - Clases abstractas.
 * - Modificadores de acceso (protected, private, public).
 * - Superclase para Usuario y Cliente.
 * - Polimorfismo en tiempo de ejecución mediante método abstracto.
 */
public abstract class Persona {
    protected int id;
    protected String nombreCompleto;
    protected boolean activo;

    // Constructor vacío (Sobrecarga)
    public Persona() {
        this.activo = true;
    }

    // Constructor con parámetros
    public Persona(int id, String nombreCompleto, boolean activo) {
        this.id = id;
        this.nombreCompleto = nombreCompleto;
        this.activo = activo;
    }

    // Método abstracto obligatorio para las subclases
    public abstract String getIdentificadorPrincipal();

    // Getters y Setters encapsulados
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
        this.nombreCompleto = nombreCompleto;
    }

    public boolean isActivo() {
        return activo;
    }

    public void setActivo(boolean activo) {
        this.activo = activo;
    }
}
