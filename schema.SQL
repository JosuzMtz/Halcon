CREATE TABLE roles (
	id 		TINYINT UNSIGNED 	NOT NULL AUTO_INCREMENT,
	nombre 	ENUM(
		'Admin',
		'Ventas',
		'Almacen',
		'Compras',
		'Ruta'
	) NOT NULL,
 
	PRIMARY KEY (id),
	UNIQUE KEY uq_roles_nombre (nombre)
);
 
CREATE TABLE usuarios (
	id 				INT UNSIGNED 		NOT NULL AUTO_INCREMENT,
	nombre 			VARCHAR(100) 		NOT NULL,
	email 			VARCHAR(100) 		NOT NULL,
	password_hash 	VARCHAR(100) 		NOT NULL,
	roles_id 		TINYINT UNSIGNED 	NOT NULL,
 
	PRIMARY KEY (id),
	UNIQUE KEY uq_usuarios_email (email),
	KEY idx_usuarios_rol (roles_id),             -- ← corregido: era (roles), debe ser la columna (roles_id)
 
	CONSTRAINT fk_usuarios_roles
		FOREIGN KEY (roles_id)
		REFERENCES roles (id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);
 
CREATE TABLE clientes (
	id 					INT UNSIGNED 	NOT NULL AUTO_INCREMENT,
	numero_cliente 		VARCHAR(30) 	NOT NULL,
	nombre_razon_social VARCHAR(100) 	NOT NULL,
	datos_fiscales 		VARCHAR(150) 	DEFAULT NULL,
 
	PRIMARY KEY (id),
	UNIQUE KEY uq_clientes_numero (numero_cliente)
);
 
CREATE TABLE pedidos (
	id 					INT UNSIGNED 	NOT NULL AUTO_INCREMENT,
	numero_factura 		VARCHAR(30) 	NOT NULL,
 
	cliente_id 			INT UNSIGNED 	NOT NULL,
	vendedor_id 		INT UNSIGNED 	NOT NULL,
 
	fecha_pedido 		DATETIME 		NOT NULL DEFAULT CURRENT_TIMESTAMP,
	direccion_entrega 	TEXT 			NOT NULL,
	datos_adicionales 	TEXT 			DEFAULT NULL,
	estatus 			ENUM(
							'Ordenado',
							'En_Proceso',
							'En_Ruta',
							'Entregado'
						) NOT NULL DEFAULT 'Ordenado',
	eliminado 			TINYINT(1) 		NOT NULL DEFAULT 0,
 
	PRIMARY KEY (id),
	UNIQUE KEY uq_pedidos_factura (numero_factura),
	KEY idx_pedidos_cliente (cliente_id),
	KEY idx_pedidos_vendedor (vendedor_id),
	KEY idx_pedidos_estatus (estatus),
	KEY idx_pedidos_eliminado (eliminado),
	KEY idx_pedidos_fecha (fecha_pedido),
 
	CONSTRAINT fk_pedidos_cliente
		FOREIGN KEY (cliente_id)
		REFERENCES clientes (id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT,
 
	CONSTRAINT fk_pedidos_vendedor
		FOREIGN KEY (vendedor_id)
		REFERENCES usuarios (id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);
 
CREATE TABLE fotografias (
	id 			INT UNSIGNED 	NOT NULL AUTO_INCREMENT,
	pedido_id 	INT UNSIGNED 	NOT NULL,
	subida_por 	INT UNSIGNED 	NOT NULL,
	url 		VARCHAR(500) 	NOT NULL,
	tipo 		ENUM(
					'Material_Cargado',
					'Evidencia_Entrega'
				) NOT NULL,
	fecha_hora 	DATETIME 		NOT NULL DEFAULT CURRENT_TIMESTAMP,
 
	PRIMARY KEY (id),
	KEY idx_fotografias_pedido (pedido_id),
	KEY idx_fotografias_usuario (subida_por),
 
	CONSTRAINT fk_fotografias_pedido
		FOREIGN KEY (pedido_id)
		REFERENCES pedidos (id)
		ON UPDATE CASCADE
		ON DELETE CASCADE,
 
	CONSTRAINT fk_fotografias_usuario
		FOREIGN KEY (subida_por)
		REFERENCES usuarios (id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);
 
CREATE TABLE historial_estatus (
	id 				 INT UNSIGNED 	NOT NULL AUTO_INCREMENT,
	pedido_id 		 INT UNSIGNED 	NOT NULL,
	usuario_id 		 INT UNSIGNED 	NOT NULL,
	estatus_anterior VARCHAR(20) 	DEFAULT NULL,
	estatus_nuevo 	 VARCHAR(20) 	NOT NULL,
	fecha_hora 		 DATETIME 		NOT NULL DEFAULT CURRENT_TIMESTAMP,
 
	PRIMARY KEY (id),
	KEY idx_historial_pedido (pedido_id),
	KEY idx_historial_usuario (usuario_id),
 
	CONSTRAINT fk_historial_pedido
		FOREIGN KEY (pedido_id)
		REFERENCES pedidos (id)
		ON UPDATE CASCADE
		ON DELETE CASCADE,
 
	CONSTRAINT fk_historial_usuario
		FOREIGN KEY (usuario_id)
		REFERENCES usuarios (id)
		ON UPDATE CASCADE
		ON DELETE RESTRICT
);
 