CREATE TABLE sedes (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 nombre VARCHAR(180) NOT NULL,
 institucion VARCHAR(180) NOT NULL,
 comuna VARCHAR(120) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE ofertas_academicas (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 carrera VARCHAR(180) NOT NULL,
 modalidad VARCHAR(60) NOT NULL,
 jornada VARCHAR(60) NOT NULL,
 arancel DECIMAL(12,0) NOT NULL,
 matricula DECIMAL(12,0) NOT NULL,
 sede_id BIGINT NOT NULL,
 area VARCHAR(180),
 duracion INT,
 nivel VARCHAR(180),
 descripcion VARCHAR(2000),
 grupo_comparacion VARCHAR(180),
 imagen VARCHAR(300),
 cupos INT,
 cupo_critico INT,
 CONSTRAINT fk_ofertas_sede FOREIGN KEY (sede_id) REFERENCES sedes(id)
) ENGINE=InnoDB;
