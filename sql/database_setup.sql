-- =====================================================================
-- PROYECTO SEMESTRAL - LENGUAJES DE PROGRAMACIÓN II (UTP)
-- SISTEMA WEB DE GESTIÓN DE INVENTARIO Y PUNTO DE VENTA (JavaSysWeb)
-- Motor: Microsoft SQL Server Express
-- Base de datos: JavaVentasDB
-- =====================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'JavaVentasDB')
BEGIN
    CREATE DATABASE JavaVentasDB;
END
GO

USE JavaVentasDB;
GO

-- 1. TABLA ROL
IF OBJECT_ID(N'dbo.Rol', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Rol (
        IdRol INT IDENTITY(1,1) PRIMARY KEY,
        NombreRol VARCHAR(50) NOT NULL UNIQUE,
        Descripcion VARCHAR(150) NULL,
        Activo BIT NOT NULL DEFAULT 1
    );
END
GO

-- 2. TABLA USUARIO
IF OBJECT_ID(N'dbo.Usuario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Usuario (
        IdUsuario INT IDENTITY(1,1) PRIMARY KEY,
        IdRol INT NOT NULL,
        NombreUsuario VARCHAR(50) NOT NULL UNIQUE,
        Clave VARCHAR(120) NOT NULL, -- Almacena hash BCrypt
        NombreCompleto VARCHAR(120) NOT NULL,
        ResetearClave BIT NOT NULL DEFAULT 0,
        Activo BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_Usuario_Rol FOREIGN KEY (IdRol) REFERENCES dbo.Rol(IdRol)
    );
END
GO

-- 3. TABLA UNIDAD DE MEDIDA
IF OBJECT_ID(N'dbo.UnidadMedida', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.UnidadMedida (
        IdUnidadMedida INT IDENTITY(1,1) PRIMARY KEY,
        Nombre VARCHAR(80) NOT NULL,
        Simbolo VARCHAR(20) NOT NULL,
        UnidadBase VARCHAR(50) NOT NULL,
        ValorEquivalente DECIMAL(10,2) NOT NULL DEFAULT 1.00,
        Activo BIT NOT NULL DEFAULT 1
    );
END
GO

-- 4. TABLA CATEGORIA
IF OBJECT_ID(N'dbo.Categoria', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Categoria (
        IdCategoria INT IDENTITY(1,1) PRIMARY KEY,
        Nombre VARCHAR(100) NOT NULL,
        IdUnidadMedida INT NOT NULL,
        Activo BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_Categoria_UnidadMedida FOREIGN KEY (IdUnidadMedida) REFERENCES dbo.UnidadMedida(IdUnidadMedida)
    );
END
GO

-- 5. TABLA PRODUCTO
IF OBJECT_ID(N'dbo.Producto', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Producto (
        IdProducto INT IDENTITY(1,1) PRIMARY KEY,
        Codigo VARCHAR(50) NOT NULL UNIQUE,
        Descripcion VARCHAR(200) NOT NULL,
        IdCategoria INT NOT NULL,
        PrecioCompra DECIMAL(10,2) NOT NULL DEFAULT 0.00,
        PrecioVenta DECIMAL(10,2) NOT NULL DEFAULT 0.00,
        Cantidad INT NOT NULL DEFAULT 0,
        Activo BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_Producto_Categoria FOREIGN KEY (IdCategoria) REFERENCES dbo.Categoria(IdCategoria)
    );
END
GO

-- 6. TABLA CLIENTE (Módulo adicional acordado)
IF OBJECT_ID(N'dbo.Cliente', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Cliente (
        IdCliente INT IDENTITY(1,1) PRIMARY KEY,
        NombreCompleto VARCHAR(150) NOT NULL,
        TipoDocumento VARCHAR(20) NOT NULL, -- Cédula / RUC / Pasaporte
        NumeroDocumento VARCHAR(30) NOT NULL UNIQUE,
        Telefono VARCHAR(30) NULL,
        Email VARCHAR(100) NULL,
        Direccion VARCHAR(200) NULL,
        Activo BIT NOT NULL DEFAULT 1
    );
END
GO

-- =====================================================================
-- PROCEDIMIENTOS ALMACENADOS
-- =====================================================================

-- ---------------------------------------------------------------------
-- LOGIN Y SEGURIDAD
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_loginUsuario
    @NombreUsuario VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        u.IdUsuario,
        u.IdRol,
        r.NombreRol,
        u.NombreUsuario,
        u.Clave AS HashClave,
        u.NombreCompleto,
        u.ResetearClave,
        u.Activo
    FROM dbo.Usuario u
    INNER JOIN dbo.Rol r ON u.IdRol = r.IdRol
    WHERE u.NombreUsuario = @NombreUsuario;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_cambiarClave
    @IdUsuario INT,
    @NuevaClaveHash VARCHAR(120)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Usuario
    SET Clave = @NuevaClaveHash,
        ResetearClave = 0
    WHERE IdUsuario = @IdUsuario;
END
GO

-- ---------------------------------------------------------------------
-- CRUD UNIDAD DE MEDIDA
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_listarUnidades
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdUnidadMedida, Nombre, Simbolo, UnidadBase, ValorEquivalente, Activo
    FROM dbo.UnidadMedida
    ORDER BY IdUnidadMedida ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_obtenerUnidadPorId
    @IdUnidadMedida INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdUnidadMedida, Nombre, Simbolo, UnidadBase, ValorEquivalente, Activo
    FROM dbo.UnidadMedida
    WHERE IdUnidadMedida = @IdUnidadMedida;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_insertarUnidad
    @Nombre VARCHAR(80),
    @Simbolo VARCHAR(20),
    @UnidadBase VARCHAR(50),
    @ValorEquivalente DECIMAL(10,2),
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.UnidadMedida (Nombre, Simbolo, UnidadBase, ValorEquivalente, Activo)
    VALUES (@Nombre, @Simbolo, @UnidadBase, @ValorEquivalente, @Activo);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarUnidad
    @IdUnidadMedida INT,
    @Nombre VARCHAR(80),
    @Simbolo VARCHAR(20),
    @UnidadBase VARCHAR(50),
    @ValorEquivalente DECIMAL(10,2),
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.UnidadMedida
    SET Nombre = @Nombre,
        Simbolo = @Simbolo,
        UnidadBase = @UnidadBase,
        ValorEquivalente = @ValorEquivalente,
        Activo = @Activo
    WHERE IdUnidadMedida = @IdUnidadMedida;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_cambiarEstadoUnidad
    @IdUnidadMedida INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.UnidadMedida
    SET Activo = CASE WHEN Activo = 1 THEN 0 ELSE 1 END
    WHERE IdUnidadMedida = @IdUnidadMedida;
END
GO

-- ---------------------------------------------------------------------
-- CRUD CATEGORIAS
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_listarCategorias
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        c.IdCategoria,
        c.Nombre,
        c.IdUnidadMedida,
        u.Nombre AS NombreUnidadMedida,
        c.Activo
    FROM dbo.Categoria c
    INNER JOIN dbo.UnidadMedida u ON c.IdUnidadMedida = u.IdUnidadMedida
    ORDER BY c.IdCategoria ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_obtenerCategoriaPorId
    @IdCategoria INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        c.IdCategoria,
        c.Nombre,
        c.IdUnidadMedida,
        u.Nombre AS NombreUnidadMedida,
        c.Activo
    FROM dbo.Categoria c
    INNER JOIN dbo.UnidadMedida u ON c.IdUnidadMedida = u.IdUnidadMedida
    WHERE c.IdCategoria = @IdCategoria;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_insertarCategoria
    @Nombre VARCHAR(100),
    @IdUnidadMedida INT,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Categoria (Nombre, IdUnidadMedida, Activo)
    VALUES (@Nombre, @IdUnidadMedida, @Activo);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarCategoria
    @IdCategoria INT,
    @Nombre VARCHAR(100),
    @IdUnidadMedida INT,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Categoria
    SET Nombre = @Nombre,
        IdUnidadMedida = @IdUnidadMedida,
        Activo = @Activo
    WHERE IdCategoria = @IdCategoria;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_cambiarEstadoCategoria
    @IdCategoria INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Categoria
    SET Activo = CASE WHEN Activo = 1 THEN 0 ELSE 1 END
    WHERE IdCategoria = @IdCategoria;
END
GO

-- ---------------------------------------------------------------------
-- CRUD PRODUCTOS
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_listarProductos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        p.IdProducto,
        p.Codigo,
        p.Descripcion,
        p.IdCategoria,
        c.Nombre AS NombreCategoria,
        p.PrecioCompra,
        p.PrecioVenta,
        p.Cantidad,
        p.Activo
    FROM dbo.Producto p
    INNER JOIN dbo.Categoria c ON p.IdCategoria = c.IdCategoria
    ORDER BY p.IdProducto ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_obtenerProductoPorId
    @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        p.IdProducto,
        p.Codigo,
        p.Descripcion,
        p.IdCategoria,
        c.Nombre AS NombreCategoria,
        p.PrecioCompra,
        p.PrecioVenta,
        p.Cantidad,
        p.Activo
    FROM dbo.Producto p
    INNER JOIN dbo.Categoria c ON p.IdCategoria = c.IdCategoria
    WHERE p.IdProducto = @IdProducto;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_insertarProducto
    @Codigo VARCHAR(50),
    @Descripcion VARCHAR(200),
    @IdCategoria INT,
    @PrecioCompra DECIMAL(10,2),
    @PrecioVenta DECIMAL(10,2),
    @Cantidad INT,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, Activo)
    VALUES (@Codigo, @Descripcion, @IdCategoria, @PrecioCompra, @PrecioVenta, @Cantidad, @Activo);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarProducto
    @IdProducto INT,
    @Codigo VARCHAR(50),
    @Descripcion VARCHAR(200),
    @IdCategoria INT,
    @PrecioCompra DECIMAL(10,2),
    @PrecioVenta DECIMAL(10,2),
    @Cantidad INT,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Producto
    SET Codigo = @Codigo,
        Descripcion = @Descripcion,
        IdCategoria = @IdCategoria,
        PrecioCompra = @PrecioCompra,
        PrecioVenta = @PrecioVenta,
        Cantidad = @Cantidad,
        Activo = @Activo
    WHERE IdProducto = @IdProducto;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_cambiarEstadoProducto
    @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Producto
    SET Activo = CASE WHEN Activo = 1 THEN 0 ELSE 1 END
    WHERE IdProducto = @IdProducto;
END
GO

-- ---------------------------------------------------------------------
-- CRUD CLIENTES
-- ---------------------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.sp_listarClientes
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdCliente, NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, Activo
    FROM dbo.Cliente
    ORDER BY IdCliente ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_obtenerClientePorId
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IdCliente, NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, Activo
    FROM dbo.Cliente
    WHERE IdCliente = @IdCliente;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_insertarCliente
    @NombreCompleto VARCHAR(150),
    @TipoDocumento VARCHAR(20),
    @NumeroDocumento VARCHAR(30),
    @Telefono VARCHAR(30),
    @Email VARCHAR(100),
    @Direccion VARCHAR(200),
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, Activo)
    VALUES (@NombreCompleto, @TipoDocumento, @NumeroDocumento, @Telefono, @Email, @Direccion, @Activo);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_actualizarCliente
    @IdCliente INT,
    @NombreCompleto VARCHAR(150),
    @TipoDocumento VARCHAR(20),
    @NumeroDocumento VARCHAR(30),
    @Telefono VARCHAR(30),
    @Email VARCHAR(100),
    @Direccion VARCHAR(200),
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Cliente
    SET NombreCompleto = @NombreCompleto,
        TipoDocumento = @TipoDocumento,
        NumeroDocumento = @NumeroDocumento,
        Telefono = @Telefono,
        Email = @Email,
        Direccion = @Direccion,
        Activo = @Activo
    WHERE IdCliente = @IdCliente;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_cambiarEstadoCliente
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Cliente
    SET Activo = CASE WHEN Activo = 1 THEN 0 ELSE 1 END
    WHERE IdCliente = @IdCliente;
END
GO

-- =====================================================================
-- DATOS SEMILLA / INICIALES DE PRUEBA
-- =====================================================================

-- Roles
IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE NombreRol = 'Administrador')
    INSERT INTO dbo.Rol (NombreRol, Descripcion, Activo) VALUES ('Administrador', 'Acceso total al sistema', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE NombreRol = 'Empleado')
    INSERT INTO dbo.Rol (NombreRol, Descripcion, Activo) VALUES ('Empleado', 'Acceso operativo a inventario y ventas', 1);

-- Usuarios con contraseñas BCrypt válidas:
-- admin / Admin123* (ResetearClave = 0)
-- empleado / Empleado123* (ResetearClave = 1, para probar flujo de cambio obligatorio)
IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE NombreUsuario = 'admin')
BEGIN
    INSERT INTO dbo.Usuario (IdRol, NombreUsuario, Clave, NombreCompleto, ResetearClave, Activo)
    VALUES (1, 'admin', '$2a$12$bVD9WI.LPZpl9AhOx2pmLuU1WOfoE8dZAgD9YqwR9Bf.INlQRtykq', 'Administrador Principal', 0, 1);
END

IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE NombreUsuario = 'empleado')
BEGIN
    INSERT INTO dbo.Usuario (IdRol, NombreUsuario, Clave, NombreCompleto, ResetearClave, Activo)
    VALUES (2, 'empleado', '$2a$12$jcFFEg/fVh4xKkiCyW3CJeNSLROIWZgZNU2P3ZC.J4lyoV01t/.vi', 'Carlos Pérez (Empleado)', 1, 1);
END

-- Unidades de Medida
IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE Simbolo = 'und')
    INSERT INTO dbo.UnidadMedida (Nombre, Simbolo, UnidadBase, ValorEquivalente, Activo) VALUES ('Unidad', 'und', 'und', 1.00, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE Simbolo = 'dz')
    INSERT INTO dbo.UnidadMedida (Nombre, Simbolo, UnidadBase, ValorEquivalente, Activo) VALUES ('Docena', 'dz', 'und', 12.00, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE Simbolo = 'kg')
    INSERT INTO dbo.UnidadMedida (Nombre, Simbolo, UnidadBase, ValorEquivalente, Activo) VALUES ('Kilogramo', 'kg', 'g', 1000.00, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida WHERE Simbolo = 'lt')
    INSERT INTO dbo.UnidadMedida (Nombre, Simbolo, UnidadBase, ValorEquivalente, Activo) VALUES ('Litro', 'lt', 'ml', 1000.00, 1);

-- Categorías
IF NOT EXISTS (SELECT 1 FROM dbo.Categoria WHERE Nombre = 'Bebidas')
    INSERT INTO dbo.Categoria (Nombre, IdUnidadMedida, Activo) VALUES ('Bebidas', 1, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Categoria WHERE Nombre = 'Lácteos')
    INSERT INTO dbo.Categoria (Nombre, IdUnidadMedida, Activo) VALUES ('Lácteos', 1, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Categoria WHERE Nombre = 'Snacks')
    INSERT INTO dbo.Categoria (Nombre, IdUnidadMedida, Activo) VALUES ('Snacks', 1, 1);

-- Productos
IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'PRD001')
    INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, Activo)
    VALUES ('PRD001', 'Jugo de Naranja 1L', 1, 0.95, 1.50, 120, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'PRD002')
    INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, Activo)
    VALUES ('PRD002', 'Leche Entera 1L', 2, 0.85, 1.30, 80, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'PRD003')
    INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, Activo)
    VALUES ('PRD003', 'Papas Fritas Clásicas 150g', 3, 0.60, 1.10, 50, 1);

-- Clientes
IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '8-123-456')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, Activo)
    VALUES ('Juan Rodríguez', 'Cédula', '8-123-456', '6543-2109', 'juan.rodriguez@email.com', 'Betania, Ciudad de Panamá', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '4-789-101')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, Activo)
    VALUES ('Distribuidora El Sol S.A.', 'RUC', '4-789-101', '222-3344', 'contacto@elsol.com', 'Vía España, Panamá', 1);
GO

PRINT 'Base de datos JavaVentasDB y objetos creados con éxito.';
GO
