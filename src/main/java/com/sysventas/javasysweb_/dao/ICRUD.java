package com.sysventas.javasysweb_.dao;

import java.sql.SQLException;
import java.util.List;

/**
 * Interfaz genérica para operaciones CRUD.
 * Aplica el concepto de Abstracción e Interfaces en POO.
 * @param <T> Tipo de entidad con la que trabajará el DAO.
 */
public interface ICRUD<T> {
    List<T> listar() throws SQLException;
    T obtenerPorId(int id) throws SQLException;
    boolean insertar(T entidad) throws SQLException;
    boolean actualizar(T entidad) throws SQLException;
    boolean cambiarEstado(int id) throws SQLException;
}
