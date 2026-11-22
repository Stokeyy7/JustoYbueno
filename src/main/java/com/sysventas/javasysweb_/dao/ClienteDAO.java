package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionBD;
import com.sysventas.javasysweb_.model.Cliente;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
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
                lista.add(c);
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
                    return new Cliente(
                            rs.getInt("IdCliente"),
                            rs.getString("NombreCompleto"),
                            rs.getString("TipoDocumento"),
                            rs.getString("NumeroDocumento"),
                            rs.getString("Telefono"),
                            rs.getString("Email"),
                            rs.getString("Direccion"),
                            rs.getBoolean("Activo")
                    );
                }
            }
        }
        return null;
    }

    @Override
    public boolean insertar(Cliente c) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_insertarCliente(?, ?, ?, ?, ?, ?, ?)}")) {

            cs.setString(1, c.getNombreCompleto());
            cs.setString(2, c.getTipoDocumento());
            cs.setString(3, c.getNumeroDocumento());
            cs.setString(4, c.getTelefono());
            cs.setString(5, c.getEmail());
            cs.setString(6, c.getDireccion());
            cs.setBoolean(7, c.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean actualizar(Cliente c) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_actualizarCliente(?, ?, ?, ?, ?, ?, ?, ?)}")) {

            cs.setInt(1, c.getIdCliente());
            cs.setString(2, c.getNombreCompleto());
            cs.setString(3, c.getTipoDocumento());
            cs.setString(4, c.getNumeroDocumento());
            cs.setString(5, c.getTelefono());
            cs.setString(6, c.getEmail());
            cs.setString(7, c.getDireccion());
            cs.setBoolean(8, c.isActivo());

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
}
