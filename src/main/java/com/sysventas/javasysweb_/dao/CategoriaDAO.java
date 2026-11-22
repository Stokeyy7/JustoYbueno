package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionBD;
import com.sysventas.javasysweb_.model.Categoria;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CategoriaDAO implements ICRUD<Categoria> {

    @Override
    public List<Categoria> listar() throws SQLException {
        List<Categoria> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_listarCategorias()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                Categoria c = new Categoria(
                        rs.getInt("IdCategoria"),
                        rs.getString("Nombre"),
                        rs.getInt("IdUnidadMedida"),
                        rs.getString("NombreUnidadMedida"),
                        rs.getBoolean("Activo")
                );
                lista.add(c);
            }
        }
        return lista;
    }

    @Override
    public Categoria obtenerPorId(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_obtenerCategoriaPorId(?)}")) {

            cs.setInt(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    return new Categoria(
                            rs.getInt("IdCategoria"),
                            rs.getString("Nombre"),
                            rs.getInt("IdUnidadMedida"),
                            rs.getString("NombreUnidadMedida"),
                            rs.getBoolean("Activo")
                    );
                }
            }
        }
        return null;
    }

    @Override
    public boolean insertar(Categoria c) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_insertarCategoria(?, ?, ?)}")) {

            cs.setString(1, c.getNombre());
            cs.setInt(2, c.getIdUnidadMedida());
            cs.setBoolean(3, c.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean actualizar(Categoria c) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_actualizarCategoria(?, ?, ?, ?)}")) {

            cs.setInt(1, c.getIdCategoria());
            cs.setString(2, c.getNombre());
            cs.setInt(3, c.getIdUnidadMedida());
            cs.setBoolean(4, c.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean cambiarEstado(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_cambiarEstadoCategoria(?)}")) {

            cs.setInt(1, id);
            return cs.executeUpdate() > 0;
        }
    }
}
