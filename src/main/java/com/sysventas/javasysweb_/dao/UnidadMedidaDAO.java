package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionBD;
import com.sysventas.javasysweb_.model.UnidadMedida;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class UnidadMedidaDAO implements ICRUD<UnidadMedida> {

    @Override
    public List<UnidadMedida> listar() throws SQLException {
        List<UnidadMedida> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_listarUnidades()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                UnidadMedida u = new UnidadMedida(
                        rs.getInt("IdUnidadMedida"),
                        rs.getString("Nombre"),
                        rs.getString("Simbolo"),
                        rs.getString("UnidadBase"),
                        rs.getDouble("ValorEquivalente"),
                        rs.getBoolean("Activo")
                );
                lista.add(u);
            }
        }
        return lista;
    }

    @Override
    public UnidadMedida obtenerPorId(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_obtenerUnidadPorId(?)}")) {

            cs.setInt(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    return new UnidadMedida(
                            rs.getInt("IdUnidadMedida"),
                            rs.getString("Nombre"),
                            rs.getString("Simbolo"),
                            rs.getString("UnidadBase"),
                            rs.getDouble("ValorEquivalente"),
                            rs.getBoolean("Activo")
                    );
                }
            }
        }
        return null;
    }

    @Override
    public boolean insertar(UnidadMedida u) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_insertarUnidad(?, ?, ?, ?, ?)}")) {

            cs.setString(1, u.getNombre());
            cs.setString(2, u.getSimbolo());
            cs.setString(3, u.getUnidadBase());
            cs.setDouble(4, u.getValorEquivalente());
            cs.setBoolean(5, u.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean actualizar(UnidadMedida u) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_actualizarUnidad(?, ?, ?, ?, ?, ?)}")) {

            cs.setInt(1, u.getIdUnidadMedida());
            cs.setString(2, u.getNombre());
            cs.setString(3, u.getSimbolo());
            cs.setString(4, u.getUnidadBase());
            cs.setDouble(5, u.getValorEquivalente());
            cs.setBoolean(6, u.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean cambiarEstado(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_cambiarEstadoUnidad(?)}")) {

            cs.setInt(1, id);
            return cs.executeUpdate() > 0;
        }
    }
}
