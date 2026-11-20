// Clase para verificar la conexión con SQL Server sin iniciar Apache Tomcat.
package com.sysventas.javasysweb_.config;

import java.sql.Connection;

public class ProbarConexion {
    public static void main(String[] args) {
        System.out.println("Probando conexión con SQL Server...");
        try (Connection cn = ConexionBD.getConexion()) {
            if (cn != null && !cn.isClosed()) {
                System.out.println("✅ ¡Conexión Exitosa...!");
                System.out.println("Base de Datos: " + cn.getCatalog());
                System.out.println("Servidor: " + cn.getMetaData().getDatabaseProductName());
            }
        } catch (Exception e) {
            System.err.println("❌ ¡Error al conectarse con SQL Server!");
            System.err.println(e.getMessage());
            // Muestra en la consola el detalle técnico de una excepción o error
            e.printStackTrace();
        }
    } // Cierre del método main()
} // Cierre de la clase