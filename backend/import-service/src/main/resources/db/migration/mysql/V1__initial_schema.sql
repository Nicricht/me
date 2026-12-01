CREATE TABLE importaciones (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 archivo VARCHAR(255) NOT NULL,
 estado VARCHAR(40) NOT NULL,
 created_at DATETIME(6) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE errores_importacion (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 fila INT NOT NULL,
 mensaje VARCHAR(500) NOT NULL,
 importacion_id BIGINT NOT NULL,
 CONSTRAINT fk_errores_importacion FOREIGN KEY (importacion_id) REFERENCES importaciones(id)
) ENGINE=InnoDB;
