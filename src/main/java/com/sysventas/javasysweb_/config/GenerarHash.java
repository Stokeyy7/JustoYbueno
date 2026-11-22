package com.sysventas.javasysweb_.config;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Clase de utilidad para generar contraseñas encriptadas con BCrypt.
 * Permite generar hashes para usuarios de prueba como admin y empleado.
 */
public class GenerarHash {
    public static void main(String[] args) {
        String claveAdmin = "Admin123*";
        String claveEmpleado = "Empleado123*";

        // Generar hash con costo computacional 12
        String hashAdmin = BCrypt.hashpw(claveAdmin, BCrypt.gensalt(12));
        String hashEmpleado = BCrypt.hashpw(claveEmpleado, BCrypt.gensalt(12));

        System.out.println("===============================================");
        System.out.println("HASH BCRYPT GENERADOS PARA SQL SERVER:");
        System.out.println("===============================================");
        System.out.println("Administrador (Admin123*):");
        System.out.println(hashAdmin);
        System.out.println("Empleado (Empleado123*):");
        System.out.println(hashEmpleado);
        System.out.println("===============================================");
    }
}
