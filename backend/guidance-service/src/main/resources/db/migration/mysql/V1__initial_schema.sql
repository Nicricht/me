CREATE TABLE solicitudes_orientacion (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 estudiante_email VARCHAR(255) NOT NULL,
 oferta_id BIGINT NOT NULL,
 motivo VARCHAR(1000) NOT NULL,
 fecha_hora DATETIME(6) NOT NULL,
 estado VARCHAR(30) NOT NULL,
 orientador_email VARCHAR(255),
 created_at DATETIME(6) NOT NULL,
 updated_at DATETIME(6) NOT NULL,
 resultado VARCHAR(1000),
 observacion VARCHAR(1000)
) ENGINE=InnoDB;
CREATE TABLE historial_solicitud (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 estado VARCHAR(30) NOT NULL,
 detalle VARCHAR(500) NOT NULL,
 fecha DATETIME(6) NOT NULL,
 solicitud_id BIGINT NOT NULL,
 CONSTRAINT fk_historial_solicitud FOREIGN KEY (solicitud_id) REFERENCES solicitudes_orientacion(id)
) ENGINE=InnoDB;
CREATE TABLE solicitud_ofertas_comparadas (
 solicitud_id BIGINT NOT NULL,
 oferta_id BIGINT NOT NULL,
 PRIMARY KEY (solicitud_id, oferta_id),
 CONSTRAINT fk_comparadas_solicitud FOREIGN KEY (solicitud_id) REFERENCES solicitudes_orientacion(id)
) ENGINE=InnoDB;
