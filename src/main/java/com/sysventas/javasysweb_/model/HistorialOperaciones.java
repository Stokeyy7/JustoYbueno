package com.sysventas.javasysweb_.model;

import java.util.Collection;
import java.util.LinkedList;
import java.util.List;

/**
 * Mantiene en memoria las últimas operaciones realizadas durante la sesión.
 */
public class HistorialOperaciones {
    public static final int CAPACIDAD_MAXIMA = 10;

    private final LinkedList<String> historial;

    public HistorialOperaciones() {
        this.historial = new LinkedList<>();
    }

    public void registrarAccion(String descripcion) {
        if (descripcion != null && !descripcion.isBlank()) {
            this.historial.addFirst(descripcion);
            if (this.historial.size() > CAPACIDAD_MAXIMA) {
                this.historial.removeLast();
            }
        }
    }

    public String obtenerAccion(int indice) {
        if (indice >= 0 && indice < this.historial.size()) {
            return this.historial.get(indice);
        }
        return null;
    }

    public List<String> getListaAcciones() {
        return new LinkedList<>(this.historial);
    }

    public int contarAccionesConPalabra(String palabra) {
        int contador = 0;
        for (int i = 0; i < this.historial.size(); i++) {
            String item = this.historial.get(i);
            if (item != null && item.toLowerCase().contains(palabra.toLowerCase())) {
                contador++;
            }
        }
        return contador;
    }

    public String formatearHistorialComoTexto() {
        StringBuilder sb = new StringBuilder();
        Collection<String> coleccion = this.historial;
        for (String accion : coleccion) {
            sb.append("- ").append(accion).append("\n");
        }
        return sb.toString();
    }

    public int getCantidadRegistros() {
        return this.historial.size();
    }
}
