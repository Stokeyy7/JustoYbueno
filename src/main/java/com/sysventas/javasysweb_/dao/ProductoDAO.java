package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionBD;
import com.sysventas.javasysweb_.model.Producto;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ProductoDAO implements ICRUD<Producto> {

    @Override
    public List<Producto> listar() throws SQLException {
        List<Producto> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_listarProductos()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                lista.add(mapearProducto(rs, false));
            }
        }
        return lista;
    }

    public List<Producto> listarMasVendidosPorCategoria() throws SQLException {
        List<Producto> lista = new ArrayList<>();
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_productosMasVendidosPorCategoria()}");
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                lista.add(mapearProducto(rs, true));
            }
        }
        return lista;
    }

    @Override
    public Producto obtenerPorId(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_obtenerProductoPorId(?)}")) {

            cs.setInt(1, id);
            try (ResultSet rs = cs.executeQuery()) {
                if (rs.next()) {
                    return mapearProducto(rs, false);
                }
            }
        }
        return null;
    }

    @Override
    public boolean insertar(Producto p) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_insertarProducto(?, ?, ?, ?, ?, ?, ?, ?)}")) {

            cs.setString(1, p.getCodigo());
            cs.setString(2, p.getDescripcion());
            cs.setInt(3, p.getIdCategoria());
            cs.setDouble(4, p.getPrecioCompra());
            cs.setDouble(5, p.getPrecioVenta());
            cs.setInt(6, p.getCantidad());
            cs.setInt(7, p.getUnidadesVendidas());
            cs.setBoolean(8, p.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean actualizar(Producto p) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_actualizarProducto(?, ?, ?, ?, ?, ?, ?, ?, ?)}")) {

            cs.setInt(1, p.getIdProducto());
            cs.setString(2, p.getCodigo());
            cs.setString(3, p.getDescripcion());
            cs.setInt(4, p.getIdCategoria());
            cs.setDouble(5, p.getPrecioCompra());
            cs.setDouble(6, p.getPrecioVenta());
            cs.setInt(7, p.getCantidad());
            cs.setInt(8, p.getUnidadesVendidas());
            cs.setBoolean(9, p.isActivo());

            return cs.executeUpdate() > 0;
        }
    }

    @Override
    public boolean cambiarEstado(int id) throws SQLException {
        try (Connection cn = ConexionBD.getConexion();
             CallableStatement cs = cn.prepareCall("{call sp_cambiarEstadoProducto(?)}")) {

            cs.setInt(1, id);
            return cs.executeUpdate() > 0;
        }
    }

    private Producto mapearProducto(ResultSet rs, boolean incluirRanking) throws SQLException {
        Producto p = new Producto(
                rs.getInt("IdProducto"),
                rs.getString("Codigo"),
                rs.getString("Descripcion"),
                rs.getInt("IdCategoria"),
                rs.getString("NombreCategoria"),
                rs.getDouble("PrecioCompra"),
                rs.getDouble("PrecioVenta"),
                rs.getInt("Cantidad"),
                rs.getBoolean("Activo")
        );
        p.setUnidadesVendidas(rs.getInt("UnidadesVendidas"));
        if (incluirRanking) {
            p.setPosicionCategoria(rs.getInt("PosicionCategoria"));
        }
        return p;
    }
}
