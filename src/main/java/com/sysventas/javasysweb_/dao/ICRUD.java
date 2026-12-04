package com.sysventas.javasysweb_.dao;

import java.sql.SQLException;
import java.util.List;

/**
 * Contrato genérico de operaciones CRUD para los DAOs del sistema.
 */
public interface ICRUD<T> {
    List<T> listar() throws SQLException;
    T obtenerPorId(int id) throws SQLException;
    boolean insertar(T entidad) throws SQLException;
    boolean actualizar(T entidad) throws SQLException;
    boolean cambiarEstado(int id) throws SQLException;
}
