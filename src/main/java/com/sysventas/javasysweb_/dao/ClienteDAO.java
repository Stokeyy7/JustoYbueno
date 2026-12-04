package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionBD;
import com.sysventas.javasysweb_.model.Cliente;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class ClienteDAO implements ICRUD<Cliente> {

    @Override
    public List<Cliente> listar() throws SQLException {
        List<Cliente> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_listarClientes()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                lista.add(mapearCliente(rs));
            }
        }
        return lista;
    }

    @Override
    public Cliente obtenerPorId(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_obtenerClientePorId(?)}")) {

            cs.setInt(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    return mapearCliente(rs);
                }
            }
        }
        return null;
    }

    @Override
    public boolean insertar(Cliente c) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_insertarCliente(?, ?, ?, ?, ?, ?, ?, ?)}")) {

            cs.setString(1, c.getNombreCompleto());
            cs.setString(2, c.getTipoDocumento());
            cs.setString(3, c.getNumeroDocumento());
            cs.setString(4, c.getTelefono());
            cs.setString(5, c.getEmail());
            cs.setString(6, c.getDireccion());
            if (c.getIdProductoFavorito() > 0) {
                cs.setInt(7, c.getIdProductoFavorito());
            } else {
                cs.setNull(7, Types.INTEGER);
            }
            cs.setBoolean(8, c.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean actualizar(Cliente c) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_actualizarCliente(?, ?, ?, ?, ?, ?, ?, ?, ?)}")) {

            cs.setInt(1, c.getIdCliente());
            cs.setString(2, c.getNombreCompleto());
            cs.setString(3, c.getTipoDocumento());
            cs.setString(4, c.getNumeroDocumento());
            cs.setString(5, c.getTelefono());
            cs.setString(6, c.getEmail());
            cs.setString(7, c.getDireccion());
            if (c.getIdProductoFavorito() > 0) {
                cs.setInt(8, c.getIdProductoFavorito());
            } else {
                cs.setNull(8, Types.INTEGER);
            }
            cs.setBoolean(9, c.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean cambiarEstado(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_cambiarEstadoCliente(?)}")) {

            cs.setInt(1, id);
            return cs.executeUpdate() > 0;
        }
    }

    private Cliente mapearCliente(ResultSet rs) throws SQLException {
        Cliente c = new Cliente(
                rs.getInt("IdCliente"),
                rs.getString("NombreCompleto"),
                rs.getString("TipoDocumento"),
                rs.getString("NumeroDocumento"),
                rs.getString("Telefono"),
                rs.getString("Email"),
                rs.getString("Direccion"),
                rs.getBoolean("Activo")
        );
        c.setIdProductoFavorito(rs.getInt("IdProductoFavorito"));
        c.setCodigoProductoFavorito(rs.getString("CodigoProductoFavorito"));
        c.setNombreProductoFavorito(rs.getString("NombreProductoFavorito"));
        return c;
    }
}
