-- =====================================================================
-- SCRIPT DE BASE DE DATOS: Ventas (SQL Server 2022)
-- Sistema de Gestión de Inventario - Justo & Bueno
-- =====================================================================

IF DB_ID('Ventas') IS NULL
BEGIN
    CREATE DATABASE Ventas;
END
GO

USE Ventas;
GO

-- 1. CREAR O ADAPTAR TABLA dbo.UnidadMedida
IF OBJECT_ID(N'dbo.UnidadMedida', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.UnidadMedida (
        IdUnidadMedida INT IDENTITY(1,1) PRIMARY KEY,
        nombreUnidad VARCHAR(50) NOT NULL,
        simbolo VARCHAR(20) NOT NULL,
        unidadBase VARCHAR(50) NOT NULL,
        valorEquivalente DECIMAL(10,2) NOT NULL DEFAULT 1.00,
        Activo BIT NOT NULL CONSTRAINT DF_UnidadMedida_Activo DEFAULT 1
    );
END
GO

IF COL_LENGTH('dbo.UnidadMedida', 'Activo') IS NULL
BEGIN
    ALTER TABLE dbo.UnidadMedida
    ADD Activo BIT NOT NULL CONSTRAINT DF_UnidadMedida_Activo DEFAULT 1;
END
GO

ALTER TABLE dbo.UnidadMedida ALTER COLUMN simbolo VARCHAR(20) NOT NULL;
ALTER TABLE dbo.UnidadMedida ALTER COLUMN unidadBase VARCHAR(50) NOT NULL;
ALTER TABLE dbo.UnidadMedida ALTER COLUMN valorEquivalente DECIMAL(10,2) NOT NULL;
GO

-- Eliminar filas duplicadas no referenciadas conservando las 6 unidades base originales
DELETE FROM dbo.UnidadMedida
WHERE IdUnidadMedida > 6
  AND IdUnidadMedida NOT IN (
      SELECT DISTINCT IdUnidadMedida
      FROM dbo.Categoria
      WHERE IdUnidadMedida IS NOT NULL
  );
GO

-- 2. CREAR O ADAPTAR TABLA dbo.Categoria
IF OBJECT_ID(N'dbo.Categoria', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Categoria (
        IdCategoria INT IDENTITY(1,1) PRIMARY KEY,
        nombreCategoria VARCHAR(100) NOT NULL,
        IdUnidadMedida INT NULL,
        Activo BIT NULL DEFAULT 1,
        CONSTRAINT FK_Categoria_UnidadMedida FOREIGN KEY (IdUnidadMedida) REFERENCES dbo.UnidadMedida(IdUnidadMedida)
    );
END
GO

ALTER TABLE dbo.Categoria ALTER COLUMN nombreCategoria VARCHAR(100) NOT NULL;
UPDATE dbo.Categoria SET Activo = 1 WHERE Activo IS NULL;
GO

-- 3. CREAR O ADAPTAR TABLA dbo.Producto
IF OBJECT_ID(N'dbo.Producto', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Producto (
        IdProducto INT IDENTITY(1,1) PRIMARY KEY,
        IdCategoria INT NULL,
        Codigo VARCHAR(50) NOT NULL UNIQUE,
        Descripcion VARCHAR(200) NOT NULL,
        PrecioCompra DECIMAL(10,2) NOT NULL DEFAULT 0.00,
        PrecioVenta DECIMAL(10,2) NOT NULL DEFAULT 0.00,
        Cantidad INT NOT NULL DEFAULT 0,
        Activo BIT NULL DEFAULT 1,
        CONSTRAINT FK_Producto_Categoria FOREIGN KEY (IdCategoria) REFERENCES dbo.Categoria(IdCategoria)
    );
END
GO

ALTER TABLE dbo.Producto ALTER COLUMN Descripcion VARCHAR(200) NOT NULL;
UPDATE dbo.Producto SET Activo = 1 WHERE Activo IS NULL;
IF COL_LENGTH('dbo.Producto', 'UnidadesVendidas') IS NULL
BEGIN
    ALTER TABLE dbo.Producto
    ADD UnidadesVendidas INT NOT NULL CONSTRAINT DF_Producto_UnidadesVendidas DEFAULT 0;
END
GO

-- 4. CREAR TABLA ROL (Si no existe)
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

-- 5. CREAR TABLA USUARIO (Si no existe)
IF OBJECT_ID(N'dbo.Usuario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Usuario (
        IdUsuario INT IDENTITY(1,1) PRIMARY KEY,
        IdRol INT NOT NULL,
        NombreUsuario VARCHAR(50) NOT NULL UNIQUE,
        Clave VARCHAR(120) NOT NULL,
        NombreCompleto VARCHAR(120) NOT NULL,
        ResetearClave BIT NOT NULL DEFAULT 0,
        Activo BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_Usuario_Rol FOREIGN KEY (IdRol) REFERENCES dbo.Rol(IdRol)
    );
END
GO

-- 6. CREAR TABLA CLIENTE (Módulo adicional aprobado)
IF OBJECT_ID(N'dbo.Cliente', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Cliente (
        IdCliente INT IDENTITY(1,1) PRIMARY KEY,
        NombreCompleto VARCHAR(150) NOT NULL,
        TipoDocumento VARCHAR(20) NOT NULL,
        NumeroDocumento VARCHAR(30) NOT NULL UNIQUE,
        Telefono VARCHAR(30) NULL,
        Email VARCHAR(100) NULL,
        Direccion VARCHAR(200) NULL,
        IdProductoFavorito INT NULL,
        Activo BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_Cliente_ProductoFavorito FOREIGN KEY (IdProductoFavorito) REFERENCES dbo.Producto(IdProducto)
    );
END
GO

IF COL_LENGTH('dbo.Cliente', 'IdProductoFavorito') IS NULL
BEGIN
    ALTER TABLE dbo.Cliente ADD IdProductoFavorito INT NULL;
    ALTER TABLE dbo.Cliente ADD CONSTRAINT FK_Cliente_ProductoFavorito
        FOREIGN KEY (IdProductoFavorito) REFERENCES dbo.Producto(IdProducto);
END
GO

-- =====================================================================
-- PROCEDIMIENTOS ALMACENADOS
-- =====================================================================

-- LOGIN Y SEGURIDAD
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
    UPDATE dbo.Usuario
    SET Clave = @NuevaClaveHash,
        ResetearClave = 0
    WHERE IdUsuario = @IdUsuario;
END
GO

-- CRUD UNIDAD DE MEDIDA
CREATE OR ALTER PROCEDURE dbo.sp_listarUnidades
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        IdUnidadMedida,
        nombreUnidad AS Nombre,
        simbolo AS Simbolo,
        unidadBase AS UnidadBase,
        valorEquivalente AS ValorEquivalente,
        ISNULL(Activo, 1) AS Activo
    FROM dbo.UnidadMedida
    ORDER BY IdUnidadMedida ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_obtenerUnidadPorId
    @IdUnidadMedida INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        IdUnidadMedida,
        nombreUnidad AS Nombre,
        simbolo AS Simbolo,
        unidadBase AS UnidadBase,
        valorEquivalente AS ValorEquivalente,
        ISNULL(Activo, 1) AS Activo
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
    INSERT INTO dbo.UnidadMedida (nombreUnidad, simbolo, unidadBase, valorEquivalente, Activo)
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
    SET nombreUnidad = @Nombre,
        simbolo = @Simbolo,
        unidadBase = @UnidadBase,
        valorEquivalente = @ValorEquivalente,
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
    SET Activo = CASE WHEN ISNULL(Activo, 1) = 1 THEN 0 ELSE 1 END
    WHERE IdUnidadMedida = @IdUnidadMedida;
END
GO

-- CRUD CATEGORIAS
CREATE OR ALTER PROCEDURE dbo.sp_listarCategorias
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        c.IdCategoria,
        c.nombreCategoria AS Nombre,
        c.IdUnidadMedida,
        u.nombreUnidad AS NombreUnidadMedida,
        ISNULL(c.Activo, 1) AS Activo
    FROM dbo.Categoria c
    LEFT JOIN dbo.UnidadMedida u ON c.IdUnidadMedida = u.IdUnidadMedida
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
        c.nombreCategoria AS Nombre,
        c.IdUnidadMedida,
        u.nombreUnidad AS NombreUnidadMedida,
        ISNULL(c.Activo, 1) AS Activo
    FROM dbo.Categoria c
    LEFT JOIN dbo.UnidadMedida u ON c.IdUnidadMedida = u.IdUnidadMedida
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
    INSERT INTO dbo.Categoria (nombreCategoria, IdUnidadMedida, Activo)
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
    SET nombreCategoria = @Nombre,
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
    SET Activo = CASE WHEN ISNULL(Activo, 1) = 1 THEN 0 ELSE 1 END
    WHERE IdCategoria = @IdCategoria;
END
GO

-- CRUD PRODUCTOS
CREATE OR ALTER PROCEDURE dbo.sp_listarProductos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        p.IdProducto,
        p.Codigo,
        p.Descripcion,
        p.IdCategoria,
        c.nombreCategoria AS NombreCategoria,
        p.PrecioCompra,
        p.PrecioVenta,
        p.Cantidad,
        ISNULL(p.UnidadesVendidas, 0) AS UnidadesVendidas,
        ISNULL(p.Activo, 1) AS Activo
    FROM dbo.Producto p
    LEFT JOIN dbo.Categoria c ON p.IdCategoria = c.IdCategoria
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
        c.nombreCategoria AS NombreCategoria,
        p.PrecioCompra,
        p.PrecioVenta,
        p.Cantidad,
        ISNULL(p.UnidadesVendidas, 0) AS UnidadesVendidas,
        ISNULL(p.Activo, 1) AS Activo
    FROM dbo.Producto p
    LEFT JOIN dbo.Categoria c ON p.IdCategoria = c.IdCategoria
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
    @UnidadesVendidas INT = 0,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
    VALUES (@Codigo, @Descripcion, @IdCategoria, @PrecioCompra, @PrecioVenta, @Cantidad, @UnidadesVendidas, @Activo);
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
    @UnidadesVendidas INT = 0,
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
        UnidadesVendidas = @UnidadesVendidas,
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
    SET Activo = CASE WHEN ISNULL(Activo, 1) = 1 THEN 0 ELSE 1 END
    WHERE IdProducto = @IdProducto;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_productosMasVendidosPorCategoria
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        p.IdProducto,
        p.Codigo,
        p.Descripcion,
        p.IdCategoria,
        c.nombreCategoria AS NombreCategoria,
        p.PrecioCompra,
        p.PrecioVenta,
        p.Cantidad,
        ISNULL(p.UnidadesVendidas, 0) AS UnidadesVendidas,
        ISNULL(p.Activo, 1) AS Activo,
        ROW_NUMBER() OVER (
            PARTITION BY p.IdCategoria
            ORDER BY ISNULL(p.UnidadesVendidas, 0) DESC, p.IdProducto ASC
        ) AS PosicionCategoria
    FROM dbo.Producto p
    INNER JOIN dbo.Categoria c ON p.IdCategoria = c.IdCategoria
    WHERE ISNULL(p.Activo, 1) = 1 AND ISNULL(c.Activo, 1) = 1
    ORDER BY c.nombreCategoria ASC, UnidadesVendidas DESC, p.IdProducto ASC;
END
GO

-- CRUD CLIENTES
CREATE OR ALTER PROCEDURE dbo.sp_listarClientes
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        c.IdCliente,
        c.NombreCompleto,
        c.TipoDocumento,
        c.NumeroDocumento,
        c.Telefono,
        c.Email,
        c.Direccion,
        c.IdProductoFavorito,
        p.Codigo AS CodigoProductoFavorito,
        p.Descripcion AS NombreProductoFavorito,
        c.Activo
    FROM dbo.Cliente c
    LEFT JOIN dbo.Producto p ON c.IdProductoFavorito = p.IdProducto
    ORDER BY c.IdCliente ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_obtenerClientePorId
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 
        c.IdCliente,
        c.NombreCompleto,
        c.TipoDocumento,
        c.NumeroDocumento,
        c.Telefono,
        c.Email,
        c.Direccion,
        c.IdProductoFavorito,
        p.Codigo AS CodigoProductoFavorito,
        p.Descripcion AS NombreProductoFavorito,
        c.Activo
    FROM dbo.Cliente c
    LEFT JOIN dbo.Producto p ON c.IdProductoFavorito = p.IdProducto
    WHERE c.IdCliente = @IdCliente;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_insertarCliente
    @NombreCompleto VARCHAR(150),
    @TipoDocumento VARCHAR(20),
    @NumeroDocumento VARCHAR(30),
    @Telefono VARCHAR(30),
    @Email VARCHAR(100),
    @Direccion VARCHAR(200),
    @IdProductoFavorito INT = NULL,
    @Activo BIT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, IdProductoFavorito, Activo)
    VALUES (@NombreCompleto, @TipoDocumento, @NumeroDocumento, @Telefono, @Email, @Direccion, @IdProductoFavorito, @Activo);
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
    @IdProductoFavorito INT = NULL,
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
        IdProductoFavorito = @IdProductoFavorito,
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
-- DATOS DE PRUEBA ESTILO SUPERMERCADO JUSTO & BUENO
-- =====================================================================

-- Roles
IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE NombreRol = 'Administrador')
    INSERT INTO dbo.Rol (NombreRol, Descripcion, Activo) VALUES ('Administrador', 'Gerente de sucursal con acceso total', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE NombreRol = 'Empleado')
    INSERT INTO dbo.Rol (NombreRol, Descripcion, Activo) VALUES ('Empleado', 'Auxiliar de tienda e inventario', 1);

-- Usuarios (admin / Admin123* y empleado / Empleado123*)
DECLARE @IdAdminRol INT = (SELECT TOP 1 IdRol FROM dbo.Rol WHERE NombreRol = 'Administrador');
DECLARE @IdEmpleadoRol INT = (SELECT TOP 1 IdRol FROM dbo.Rol WHERE NombreRol = 'Empleado');

IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE NombreUsuario = 'admin')
    INSERT INTO dbo.Usuario (IdRol, NombreUsuario, Clave, NombreCompleto, ResetearClave, Activo)
    VALUES (@IdAdminRol, 'admin', '$2a$12$bVD9WI.LPZpl9AhOx2pmLuU1WOfoE8dZAgD9YqwR9Bf.INlQRtykq', 'Administrador Justo & Bueno', 0, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE NombreUsuario = 'empleado')
    INSERT INTO dbo.Usuario (IdRol, NombreUsuario, Clave, NombreCompleto, ResetearClave, Activo)
    VALUES (@IdEmpleadoRol, 'empleado', '$2a$12$jcFFEg/fVh4xKkiCyW3CJeNSLROIWZgZNU2P3ZC.J4lyoV01t/.vi', 'Carlos Pérez (Auxiliar)', 1, 1);

-- Unidades de Medida base (si la tabla está vacía)
IF NOT EXISTS (SELECT 1 FROM dbo.UnidadMedida)
BEGIN
    INSERT INTO dbo.UnidadMedida (nombreUnidad, simbolo, unidadBase, valorEquivalente, Activo)
    VALUES
        ('Unidad', 'und', 'und', 1.00, 1),
        ('Docena', 'dz', 'und', 12.00, 1),
        ('Gramo', 'g', 'g', 1.00, 1),
        ('Kilogramo', 'kg', 'g', 1000.00, 1),
        ('Litro', 'lt', 'ml', 1000.00, 1),
        ('Mililitro', 'ml', 'ml', 1.00, 1);
END

-- Categorías base (si la tabla está vacía)
IF NOT EXISTS (SELECT 1 FROM dbo.Categoria)
BEGIN
    DECLARE @UndUnidad INT = (SELECT TOP 1 IdUnidadMedida FROM dbo.UnidadMedida WHERE simbolo = 'und');
    DECLARE @UndDocena INT = (SELECT TOP 1 IdUnidadMedida FROM dbo.UnidadMedida WHERE simbolo = 'dz');
    DECLARE @UndKilo INT = (SELECT TOP 1 IdUnidadMedida FROM dbo.UnidadMedida WHERE simbolo = 'kg');
    DECLARE @UndLitro INT = (SELECT TOP 1 IdUnidadMedida FROM dbo.UnidadMedida WHERE simbolo = 'lt');

    INSERT INTO dbo.Categoria (nombreCategoria, IdUnidadMedida, Activo)
    VALUES
        ('Bebidas', @UndLitro, 1),
        ('Frutas y verduras', @UndKilo, 1),
        ('Panaderia', @UndDocena, 1),
        ('Abarrotes', @UndUnidad, 1),
        ('Lácteos', @UndLitro, 1),
        ('Limpieza', @UndUnidad, 1),
        ('Carnes', @UndKilo, 1);
END

-- Catálogo de productos estilo Justo & Bueno en las 7 categorías existentes
DECLARE @CatBebidas INT = (SELECT TOP 1 IdCategoria FROM dbo.Categoria WHERE nombreCategoria LIKE '%Bebida%');
DECLARE @CatFrutas INT = (SELECT TOP 1 IdCategoria FROM dbo.Categoria WHERE nombreCategoria LIKE '%Fruta%');
DECLARE @CatPanaderia INT = (SELECT TOP 1 IdCategoria FROM dbo.Categoria WHERE nombreCategoria LIKE '%Panader%');
DECLARE @CatAbarrotes INT = (SELECT TOP 1 IdCategoria FROM dbo.Categoria WHERE nombreCategoria LIKE '%Abarrote%');
DECLARE @CatLacteos INT = (SELECT TOP 1 IdCategoria FROM dbo.Categoria WHERE nombreCategoria LIKE '%L%cteo%');
DECLARE @CatLimpieza INT = (SELECT TOP 1 IdCategoria FROM dbo.Categoria WHERE nombreCategoria LIKE '%Limpieza%');
DECLARE @CatCarnes INT = (SELECT TOP 1 IdCategoria FROM dbo.Categoria WHERE nombreCategoria LIKE '%Carne%');

IF @CatBebidas IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-BEB01')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-BEB01', 'Jugo de Naranja Natural 1L', @CatBebidas, 0.90, 1.45, 95, 210, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-BEB02')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-BEB02', 'Agua Purificada Pack x6 (600ml)', @CatBebidas, 1.35, 2.15, 64, 345, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-BEB03')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-BEB03', 'Gaseosa Cola Familiar 2L', @CatBebidas, 1.15, 1.85, 48, 165, 1);
END

IF @CatFrutas IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-FRU01')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-FRU01', 'Manzana Roja Importada (kg)', @CatFrutas, 1.85, 2.75, 42, 198, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-FRU02')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-FRU02', 'Tomate Perita Fresco (kg)', @CatFrutas, 1.20, 1.95, 9, 274, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-FRU03')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-FRU03', 'Guineo Maduro Nacional (kg)', @CatFrutas, 0.70, 1.25, 58, 320, 1);
END

IF @CatPanaderia IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-PAN01')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-PAN01', 'Pan Molde Blanco Justo 500g', @CatPanaderia, 1.10, 1.75, 38, 290, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-PAN02')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-PAN02', 'Croissant Artesanal x6', @CatPanaderia, 1.65, 2.60, 11, 142, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-PAN03')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-PAN03', 'Pan Michita Tradicional x12', @CatPanaderia, 1.00, 1.60, 29, 230, 1);
END

IF @CatAbarrotes IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-ABA01')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-ABA01', 'Arroz Especial Primer Grado 5lb', @CatAbarrotes, 2.05, 2.89, 110, 480, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-ABA02')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-ABA02', 'Aceite Vegetal Dorado 900ml', @CatAbarrotes, 1.90, 2.75, 52, 260, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-ABA03')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-ABA03', 'Porotos Rojos Seleccionados 1lb', @CatAbarrotes, 0.95, 1.49, 75, 195, 1);
END

IF @CatLacteos IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-LAC01')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-LAC01', 'Leche Entera UHT 1L', @CatLacteos, 0.85, 1.29, 84, 415, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-LAC02')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-LAC02', 'Queso Blanco Prensado 400g', @CatLacteos, 2.25, 3.35, 0, 185, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-LAC03')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-LAC03', 'Yogurt Natural Bebible 1L', @CatLacteos, 1.55, 2.40, 34, 150, 1);
END

IF @CatLimpieza IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-LIM01')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-LIM01', 'Detergente Multiusos Floral 1kg', @CatLimpieza, 1.80, 2.85, 45, 255, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-LIM02')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-LIM02', 'Cloro Desinfectante Concentrado 1L', @CatLimpieza, 0.75, 1.35, 62, 310, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-LIM03')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-LIM03', 'Papel Higiénico Suave Pack x4', @CatLimpieza, 1.60, 2.50, 30, 285, 1);
END

IF @CatCarnes IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-CAR01')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-CAR01', 'Pechuga de Pollo Sin Hueso (kg)', @CatCarnes, 3.40, 4.95, 26, 268, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-CAR02')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-CAR02', 'Carne Molida Especial (kg)', @CatCarnes, 3.80, 5.45, 19, 224, 1);
    IF NOT EXISTS (SELECT 1 FROM dbo.Producto WHERE Codigo = 'JB-CAR03')
        INSERT INTO dbo.Producto (Codigo, Descripcion, IdCategoria, PrecioCompra, PrecioVenta, Cantidad, UnidadesVendidas, Activo)
        VALUES ('JB-CAR03', 'Chuleta de Cerdo Fresca (kg)', @CatCarnes, 3.10, 4.65, 13, 148, 1);
END
GO

-- Actualizar UnidadesVendidas iniciales para productos existentes si están en 0
UPDATE dbo.Producto SET UnidadesVendidas = 210 WHERE Codigo = 'JB-BEB01' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 345 WHERE Codigo = 'JB-BEB02' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 198 WHERE Codigo = 'JB-FRU01' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 274 WHERE Codigo = 'JB-FRU02' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 290 WHERE Codigo = 'JB-PAN01' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 142 WHERE Codigo = 'JB-PAN02' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 480 WHERE Codigo = 'JB-ABA01' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 260 WHERE Codigo = 'JB-ABA02' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 415 WHERE Codigo = 'JB-LAC01' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 185 WHERE Codigo = 'JB-LAC02' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 255 WHERE Codigo = 'JB-LIM01' AND UnidadesVendidas = 0;
UPDATE dbo.Producto SET UnidadesVendidas = 268 WHERE Codigo = 'JB-CAR01' AND UnidadesVendidas = 0;
GO

-- Clientes frecuentes de supermercado con su producto más comprado
DECLARE @PrdArroz INT = (SELECT TOP 1 IdProducto FROM dbo.Producto WHERE Codigo = 'JB-ABA01');
DECLARE @PrdAgua INT = (SELECT TOP 1 IdProducto FROM dbo.Producto WHERE Codigo = 'JB-BEB02');
DECLARE @PrdLeche INT = (SELECT TOP 1 IdProducto FROM dbo.Producto WHERE Codigo = 'JB-LAC01');
DECLARE @PrdPan INT = (SELECT TOP 1 IdProducto FROM dbo.Producto WHERE Codigo = 'JB-PAN01');
DECLARE @PrdPollo INT = (SELECT TOP 1 IdProducto FROM dbo.Producto WHERE Codigo = 'JB-CAR01');
DECLARE @PrdCloro INT = (SELECT TOP 1 IdProducto FROM dbo.Producto WHERE Codigo = 'JB-LIM02');

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '8-123-456')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, IdProductoFavorito, Activo)
    VALUES ('Juan Rodríguez', 'Cédula', '8-123-456', '6543-2109', 'juan.rodriguez@email.com', 'Betania, Ciudad de Panamá', @PrdArroz, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '4-789-101')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, IdProductoFavorito, Activo)
    VALUES ('Distribuidora El Sol S.A.', 'RUC', '4-789-101', '222-3344', 'compras@elsol.com', 'Vía España, Panamá', @PrdAgua, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '8-876-543')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, IdProductoFavorito, Activo)
    VALUES ('María Elena González', 'Cédula', '8-876-543', '6789-1122', 'maria.gonzalez@email.com', 'San Francisco, Panamá', @PrdLeche, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '8-452-910')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, IdProductoFavorito, Activo)
    VALUES ('Carlos Andrés Mendoza', 'Cédula', '8-452-910', '6412-8890', 'cmendoza@correo.com', 'Brisas del Golf, Panamá', @PrdPollo, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '3-210-654')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, IdProductoFavorito, Activo)
    VALUES ('Fonda Sabores del Barrio S.A.', 'RUC', '3-210-654', '261-7788', 'pedidos@saboresbarrio.com', 'Parque Lefevre, Panamá', @PrdPan, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Cliente WHERE NumeroDocumento = '8-991-234')
    INSERT INTO dbo.Cliente (NombreCompleto, TipoDocumento, NumeroDocumento, Telefono, Email, Direccion, IdProductoFavorito, Activo)
    VALUES ('Ana Lucía Torres', 'Cédula', '8-991-234', '6305-4411', 'ana.torres@correo.com', 'Costa del Este, Panamá', @PrdCloro, 1);

-- Asignar producto más comprado a los clientes existentes que aún tengan NULL
UPDATE dbo.Cliente SET IdProductoFavorito = @PrdArroz WHERE NumeroDocumento = '8-123-456' AND IdProductoFavorito IS NULL;
UPDATE dbo.Cliente SET IdProductoFavorito = @PrdAgua WHERE NumeroDocumento = '4-789-101' AND IdProductoFavorito IS NULL;
UPDATE dbo.Cliente SET IdProductoFavorito = @PrdLeche WHERE NumeroDocumento = '8-876-543' AND IdProductoFavorito IS NULL;
GO

PRINT 'Base de datos Ventas actualizada para Justo & Bueno correctamente.';
GO
