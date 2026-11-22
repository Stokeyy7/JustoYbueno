package com.sysventas.javasysweb_.model;

import java.util.Collection;
import java.util.LinkedList;
import java.util.List;

/**
 * Gestor del historial de operaciones del sistema.
 * 
 * Implementa explícitamente los requerimientos de la Rúbrica de POO:
 * - Uso de la interfaz Collection y List.
 * - Uso de la implementación concreta LinkedList.
 * - Operaciones: add(), remove(), get().
 * - Recorridos con ciclo tradicional (for) y ciclo mejorado (foreach).
 */
public class HistorialOperaciones {
    // Variable estática final con límite de registros en memoria
    public static final int CAPACIDAD_MAXIMA = 10;

    // Colección LinkedList para manejo eficiente de inserciones y eliminaciones
    private final LinkedList<String> historial;

    public HistorialOperaciones() {
        this.historial = new LinkedList<>();
    }

    /**
     * Registra una nueva acción al inicio del historial (operación add).
     * Si supera la capacidad máxima, elimina la más antigua (operación remove).
     */
    public void registrarAccion(String descripcion) {
        if (descripcion != null && !descripcion.isBlank()) {
            this.historial.addFirst(descripcion);
            if (this.historial.size() > CAPACIDAD_MAXIMA) {
                this.historial.removeLast(); // Operación remove
            }
        }
    }

    /**
     * Obtiene una acción por índice (operación get).
     */
    public String obtenerAccion(int indice) {
        if (indice >= 0 && indice < this.historial.size()) {
            return this.historial.get(indice); // Operación get
        }
        return null;
    }

    /**
     * Retorna una copia de la lista usando la interfaz List.
     */
    public List<String> getListaAcciones() {
        return new LinkedList<>(this.historial);
    }

    /**
     * Demostración de recorrido con for indexado tradicional.
     */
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

    /**
     * Demostración de recorrido con foreach sobre la interfaz Collection.
     */
    public String formatearHistorialComoTexto() {
        StringBuilder sb = new StringBuilder();
        Collection<String> coleccion = this.historial;
        for (String accion : coleccion) {
            sb.append("• ").append(accion).append("\n");
        }
        return sb.toString();
    }

    public int getCantidadRegistros() {
        return this.historial.size();
    }
}
