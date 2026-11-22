package com.sysventas.javasysweb_.dao;

import com.sysventas.javasysweb_.config.ConexionBD;
import com.sysventas.javasysweb_.model.Usuario;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Gestiona la autenticación y cambio de credenciales consultando SQL Server.
 */
public class AutenticacionDAO {

    public Usuario autenticar(String nombreUsuario, String clave) throws SQLException {
        if (nombreUsuario == null || nombreUsuario.isBlank() || clave == null || clave.isBlank()) {
            return null;
        }

        try (Connection cn = ConexionBD.getConexion();
             CallableStatement sentencia = cn.prepareCall("{call sp_loginUsuario(?)}")) {

            sentencia.setString(1, nombreUsuario.trim());

            try (ResultSet resultado = sentencia.executeQuery()) {
                if (!resultado.next()) {
                    return null;
                }

                String hashClave = resultado.getString("HashClave");
                boolean activo = resultado.getBoolean("Activo");

                if (!activo || hashClave == null) {
                    return null;
                }

                boolean claveCorrecta;
                try {
                    claveCorrecta = BCrypt.checkpw(clave, hashClave);
                } catch (IllegalArgumentException e) {
                    return null;
                }

                if (!claveCorrecta) {
                    return null;
                }

                return new Usuario(
                        resultado.getInt("IdUsuario"),
                        resultado.getInt("IdRol"),
                        resultado.getString("NombreRol"),
                        resultado.getString("NombreCompleto"),
                        resultado.getString("NombreUsuario"),
                        resultado.getBoolean("ResetearClave"),
                        activo
                );
            }
        }
    }

    public boolean cambiarClave(int idUsuario, String nuevaClave) throws SQLException {
        if (nuevaClave == null || nuevaClave.isBlank()) {
            return false;
        }

        String nuevoHash = BCrypt.hashpw(nuevaClave, BCrypt.gensalt(12));

        try (Connection cn = ConexionBD.getConexion();
             CallableStatement sentencia = cn.prepareCall("{call sp_cambiarClave(?, ?)}")) {

            sentencia.setInt(1, idUsuario);
            sentencia.setString(2, nuevoHash);

            return sentencia.executeUpdate() > 0;
        }
    }
}
