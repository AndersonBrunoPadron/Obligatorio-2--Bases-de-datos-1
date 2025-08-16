
-- Anderson Bruno
-- Nro estudiante 314202

DROP TABLE VIAJE;
DROP TABLE PASAJERO;
DROP TABLE PILOTO;
DROP TABLE DESTINO;
DROP TABLE AVION;
DROP TABLE AEROLINEA;
 
 
CREATE TABLE AEROLINEA (
    rutAerolinea VARCHAR(255) NOT NULL PRIMARY KEY,
	telefono VARCHAR(50),
    nombre VARCHAR(255),
    razonSocial VARCHAR(255) NOT NULL UNIQUE,
    pais VARCHAR(255),
    tipoVuelo VARCHAR(50) CHECK (tipoVuelo IN ('Internacional', 'Local', 'Ambas'))
);
 
CREATE TABLE AVION (
    idAvion INT PRIMARY KEY,
    matricula VARCHAR(50) UNIQUE,
    rutAerolinea VARCHAR(255),
    modelo VARCHAR(50)CHECK (modelo IN ('Boeing', 'Airbus', 'Embraer')),
    FOREIGN KEY (rutAerolinea) REFERENCES AEROLINEA(rutAerolinea)
);
 
CREATE TABLE DESTINO (
    pais VARCHAR(255) NOT NULL,
    ciudad VARCHAR(255) NOT NULL,
    cantidadHabitantes INT,
    PRIMARY KEY (pais, ciudad)
);
 
CREATE TABLE PASAJERO (
    pais VARCHAR(255) NOT NULL,
    nroDoc NUMERIC(10) NOT NULL,
    tipoDoc VARCHAR(255) NOT NULL,
    nombreCompleto VARCHAR(255),
    fechaNacimiento DATE,
    PRIMARY KEY (pais, nroDoc, tipoDoc)
);
 
CREATE TABLE PILOTO (
    numeroPiloto INT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL, 
    hsVuelo INT,
    licencia VARCHAR(255) UNIQUE
);

CREATE TABLE VIAJE (
    numeroPiloto INT NOT NULL,
    idAvion INT NOT NULL,
    paisPasajero VARCHAR(255) NOT NULL,
    nroDocPasajero NUMERIC(10) NOT NULL,
    tipoDocPasajero VARCHAR(255) NOT NULL,
    paisDestino VARCHAR(255) NOT NULL,
    ciudadDestino VARCHAR(255) NOT NULL,
    fechaViaje DATE NOT NULL,
    importe DECIMAL(10, 2)NOT NULL,
    metodoPago VARCHAR (255) NOT NULL,
    PRIMARY KEY (idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje),
    FOREIGN KEY (idAvion) REFERENCES AVION(idAvion),
    FOREIGN KEY (paisPasajero, nroDocPasajero, tipoDocPasajero) REFERENCES PASAJERO(pais, nroDoc, tipoDoc),
    FOREIGN KEY (paisDestino, ciudadDestino) REFERENCES DESTINO(pais, ciudad),
    FOREIGN KEY (numeroPiloto) REFERENCES PILOTO(numeroPiloto),
    CONSTRAINT metodo_pago_check CHECK (metodoPago IN ('Efectivo', 'Tarjeta', 'Transferencia'))
);

-- Consulta 1------------------------------------------------------------------------------------

SELECT DISTINCT 
    P. *, 
    AE.pais AS paisAerolinea, 
    AE.nombre AS nombreAerolinea, 
    A.modelo
FROM PASAJERO P
JOIN VIAJE V ON P.pais = V.paisPasajero 
    AND P.nroDoc = V.nroDocPasajero 
    AND P.tipoDoc = V.tipoDocPasajero
JOIN AVION A ON V.idAvion = A.idAvion
JOIN AEROLINEA AE ON A.rutAerolinea = AE.rutAerolinea
WHERE A.modelo IN ('Airbus', 'Embraer')
    AND NOT EXISTS (
        SELECT 1
        FROM VIAJE V4
        JOIN AVION A4 ON V4.idAvion = A4.idAvion
        JOIN AEROLINEA AE4 ON A4.rutAerolinea = AE4.rutAerolinea
        WHERE V4.paisPasajero = P.pais
          AND V4.nroDocPasajero = P.nroDoc
          AND V4.tipoDocPasajero = P.tipoDoc
          AND AE4.pais = 'España'
    )
    AND (
        (A.modelo = 'Airbus' AND NOT EXISTS (
            SELECT 1
            FROM VIAJE V2
            JOIN AVION A2 ON V2.idAvion = A2.idAvion
            WHERE V2.paisPasajero = P.pais
              AND V2.nroDocPasajero = P.nroDoc
              AND V2.tipoDocPasajero = P.tipoDoc
              AND A2.modelo = 'Embraer'
        ))
        OR
        (A.modelo = 'Embraer' AND NOT EXISTS (
            SELECT 1
            FROM VIAJE V3
            JOIN AVION A3 ON V3.idAvion = A3.idAvion
            WHERE V3.paisPasajero = P.pais
              AND V3.nroDocPasajero = P.nroDoc
              AND V3.tipoDocPasajero = P.tipoDoc
              AND A3.modelo = 'Airbus'
        ))
    );
        

-- Consulta 2 -------------------------------------------------------------------------------


SELECT 
    EXTRACT(YEAR FROM v.fechaViaje) AS anio,
    v.ciudadDestino,
    COUNT(*) AS totalViajes
FROM Viaje v
WHERE v.paisDestino = 'Australia'
GROUP BY 
    EXTRACT(YEAR FROM v.fechaViaje),
    v.ciudadDestino
HAVING 
    COUNT(*) <= 15 AND
    COUNT(*) = (
        SELECT MIN(COUNT(*))
        FROM Viaje v2
        WHERE v2.paisDestino = 'Australia' AND
            EXTRACT(YEAR FROM v2.fechaViaje) = EXTRACT(YEAR FROM v.fechaViaje)
        GROUP BY 
            v2.ciudadDestino
        HAVING 
            COUNT(*) <= 15
    )
ORDER BY 
    anio;


-- consulta 3 -----------------------------------------------------------------------------


SELECT 
    P.nombre AS NombrePiloto,
    Pa.pais AS PaisPasajero,
    Pa.nroDoc AS NumeroDocumentoPasajero,
    Pa.tipoDoc AS TipoDocumentoPasajero,
    Pa.nombreCompleto AS NombrePasajero,
    Pa.fechaNacimiento AS FechaNacimientoPasajero
FROM Viaje V
JOIN Piloto P ON V.numeroPiloto = P.numeroPiloto
JOIN Pasajero Pa ON V.paisPasajero = Pa.pais
                AND V.nroDocPasajero = Pa.nroDoc
                AND V.tipoDocPasajero = Pa.tipoDoc
JOIN Avion A ON V.idAvion = A.idAvion
WHERE V.paisDestino = 'Brasil'
    AND V.fechaViaje BETWEEN ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -9) AND ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -6) - 1
    AND EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM Pa.fechaNacimiento) BETWEEN 20 AND 30
    AND A.modelo = 'Boeing'
    AND NOT EXISTS (
        SELECT 1
        FROM Viaje V2
        JOIN Avion A2 ON V2.idAvion = A2.idAvion
        WHERE V2.paisPasajero = V.paisPasajero
          AND V2.nroDocPasajero = V.nroDocPasajero
          AND V2.tipoDocPasajero = V.tipoDocPasajero
          AND A2.modelo != 'Boeing'
    );

-- Consulta 4 ------------------------------------------------------------------------------

SELECT 
    Pa.*
FROM Pasajero Pa
JOIN Viaje V ON Pa.pais = V.paisPasajero 
           AND Pa.nroDoc = V.nroDocPasajero 
           AND Pa.tipoDoc = V.tipoDocPasajero
JOIN Piloto P ON V.numeroPiloto = P.numeroPiloto
JOIN Destino D ON V.paisDestino = D.pais 
              AND V.ciudadDestino = D.ciudad
WHERE V.metodoPago = 'Efectivo'
    AND P.hsVuelo > 3000
GROUP BY 
    Pa.pais, Pa.nroDoc, Pa.tipoDoc, Pa.nombreCompleto, Pa.fechaNacimiento
HAVING 
    COUNT(DISTINCT V.paisDestino || V.ciudadDestino) = 
    (SELECT COUNT(*) 
     FROM Destino)
ORDER BY 
    Pa.nombreCompleto;



-- consulta 5 ---------------------------------------------------------------------------------

SELECT DISTINCT
    a.*,
    v.importe AS importe_min,
    p.nombreCompleto AS nombre_pasajero
FROM pasajero p
JOIN viaje v ON p.pais = v.paisPasajero
    AND p.nroDoc = v.nroDocPasajero
    AND p.tipoDoc = v.tipoDocPasajero
JOIN avion av ON v.idAvion = av.idAvion
JOIN aerolinea a ON av.rutAerolinea = a.rutAerolinea
WHERE a.tipoVuelo = 'Internacional'
    AND v.importe = (
        SELECT MIN(v2.importe)
        FROM viaje v2
        WHERE v2.paisPasajero = v.paisPasajero
          AND v2.nroDocPasajero = v.nroDocPasajero
          AND v2.tipoDocPasajero = v.tipoDocPasajero
          AND v2.idAvion IN (
              SELECT av2.idAvion
              FROM avion av2
              JOIN aerolinea a2 ON av2.rutAerolinea = a2.rutAerolinea
              WHERE a2.tipoVuelo = 'Internacional'
          )
    )
ORDER BY a.pais, p.nombreCompleto;


-- Consulta 6 ------------------------------------------------------------------------------------

SELECT 
    Pa.nombreCompleto AS NombreCompleto,
    Pa.pais AS Pais,
    SUM(V.importe) AS ImporteTotalGastado
FROM Pasajero Pa
JOIN Viaje V ON Pa.pais = V.paisPasajero 
           AND Pa.nroDoc = V.nroDocPasajero 
           AND Pa.tipoDoc = V.tipoDocPasajero
WHERE V.fechaViaje >= ADD_MONTHS(TRUNC(SYSDATE), -12)
GROUP BY 
    Pa.nombreCompleto, Pa.pais
ORDER BY 
    Pa.nombreCompleto, Pa.pais;


-- Consulta 7 -------------------------------------------------------------------------------------

SELECT
    A.rutAerolinea,
    TO_CHAR(V.fechaViaje, 'YYYY-MM') AS Mes,
    V.paisDestino,
    V.ciudadDestino,
    COUNT(V.idAvion) AS CantidadVuelos
FROM Aerolinea A
JOIN Avion Av ON A.rutAerolinea = Av.rutAerolinea
JOIN Viaje V ON Av.idAvion = V.idAvion
GROUP BY
    A.rutAerolinea,
    TO_CHAR(V.fechaViaje, 'YYYY-MM'),
    V.paisDestino,
    V.ciudadDestino
ORDER BY
    A.rutAerolinea,
    Mes,
    V.paisDestino,
    V.ciudadDestino;


-- Consulta 8 --------------------------------------------------------------
SELECT
    V.paisDestino,
    V.ciudadDestino,
    SUM(V.importe) AS ImporteTotal,
    COUNT(*) AS CantidadVisitas,
    AVG(V.importe) AS promedio 
FROM Viaje V
WHERE V.fechaViaje >= TO_DATE('2024-01-01', 'YYYY-MM-DD')
    AND V.fechaViaje < TRUNC(SYSDATE)
GROUP BY
    V.paisDestino,
    V.ciudadDestino
HAVING
    SUM(V.importe) >= (
        SELECT AVG(V2.importe)
        FROM Viaje V2
        WHERE V2.paisDestino = V.paisDestino
            AND V2.fechaViaje >= TO_DATE('2024-01-01', 'YYYY-MM-DD')
            AND V2.fechaViaje < TRUNC(SYSDATE)
        GROUP BY
            V2.paisDestino, V2.ciudadDestino
        HAVING
            AVG(V2.importe) <= SUM(V.importe)
    )
ORDER BY
    ImporteTotal DESC;

-- Consulta 9 ---------------------------------------------------------------------------------------------

SELECT 
    V.paisDestino AS Pais,
    A.modelo AS Modelo,
    COUNT(*) AS CantidadVuelos
FROM Viaje V
JOIN Avion A ON V.idAvion = A.idAvion
JOIN Aerolinea Ae ON A.rutAerolinea = Ae.rutAerolinea
JOIN Pasajero P ON V.paisPasajero = P.pais
                AND V.nroDocPasajero = P.nroDoc
                AND V.tipoDocPasajero = P.tipoDoc
WHERE V.fechaViaje >= ADD_MONTHS(TRUNC(SYSDATE), -3)
    AND V.fechaViaje < TRUNC(SYSDATE)
    AND V.paisDestino = P.pais
    AND V.paisDestino <> Ae.pais
GROUP BY 
    V.paisDestino,
    A.modelo
HAVING 
    COUNT(*) = (
        SELECT MIN(COUNT(*))
        FROM Viaje V2
        JOIN Avion A2 ON V2.idAvion = A2.idAvion
        JOIN Aerolinea Ae2 ON A2.rutAerolinea = Ae2.rutAerolinea
        JOIN Pasajero P2 ON V2.paisPasajero = P2.pais
                         AND V2.nroDocPasajero = P2.nroDoc
                         AND V2.tipoDocPasajero = P2.tipoDoc
        WHERE V2.fechaViaje >= ADD_MONTHS(TRUNC(SYSDATE), -3)
            AND V2.fechaViaje < TRUNC(SYSDATE)
            AND V2.paisDestino = P2.pais
            AND V2.paisDestino <> Ae2.pais
            AND V2.paisDestino = V.paisDestino
        GROUP BY 
            V2.paisDestino,
            A2.modelo
    )
ORDER BY 
    Pais DESC,
    Modelo ASC;

-- Consulta 10 ----------------------------------------------------------------------------------------

    Ae.nombre AS NombreAerolinea,
    Ae.tipoVuelo AS TipoVuelo,
    TO_CHAR(V.fechaViaje, 'Q') AS Trimestre,
    V.paisDestino AS Pais,
    COUNT(*) AS CantidadVuelos,
    COUNT(DISTINCT V.numeroPiloto) AS CantidadPilotos,
    COUNT(DISTINCT V.nroDocPasajero) AS CantidadPasajeros,
    MAX(Pa.nombreCompleto) AS PasajeroMasViajes
FROM Viaje V
JOIN Avion A ON V.idAvion = A.idAvion
JOIN Aerolinea Ae ON A.rutAerolinea = Ae.rutAerolinea
JOIN Pasajero Pa ON V.paisPasajero = Pa.pais
                AND V.nroDocPasajero = Pa.nroDoc
                AND V.tipoDocPasajero = Pa.tipoDoc
WHERE V.fechaViaje >= ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
    AND V.fechaViaje < TRUNC(SYSDATE, 'YYYY')
    AND V.paisDestino IN ('Uruguay', 'Argentina', 'Brasil', 'Paraguay')
GROUP BY
    Ae.nombre,
    Ae.tipoVuelo,
    TO_CHAR(V.fechaViaje, 'Q'),
    V.paisDestino
ORDER BY
    Ae.nombre,
    Ae.tipoVuelo,
    TO_CHAR(V.fechaViaje, 'Q'),
    V.paisDestino;





-- Aerolinea Uruguay
INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('URU001', '090000001', 'AeroLocUy', 'AeroLocUy S.A.', 'Uruguay', 'Local');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('URU002', '090000002', 'AeroIntUy', 'AeroIntUy S.A.', 'Uruguay', 'Internacional');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('URU003', '090000003', 'AeroAmbUy', 'AeroAmbUy S.A.', 'Uruguay', 'Ambas');

-- Aerolinea Argentina
INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('ARG001', '090000004', 'AeroLocAr', 'AeroLocAr S.A.', 'Argentina', 'Local');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('ARG002', '090000005', 'AeroIntAr', 'AeroIntAr S.A.', 'Argentina', 'Internacional');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('ARG003', '090000006', 'AeroAmbAr', 'AeroAmbAr S.A.', 'Argentina', 'Ambas');

-- Aerolinea Brasil
INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('BRA001', '090000007', 'AeroLocBr', 'AeroLocBr S.A.', 'Brasil', 'Local');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('BRA002', '090000008', 'AeroIntBr', 'AeroIntBr S.A.', 'Brasil', 'Internacional');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('BRA003', '090000009', 'AeroAmbBr', 'AeroAmbBr S.A.', 'Brasil', 'Ambas');

-- Aerolinea España
INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('ESP001', '090000010', 'AeroLocEs', 'AeroLocEs S.A.', 'España', 'Local');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('ESP002', '090000011', 'AeroIntEs', 'AeroIntEs S.A.', 'España', 'Internacional');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('ESP003', '090000012', 'AeroAmbEs', 'AeroAmbEs S.A.', 'España', 'Ambas');

-- Aerolinea Australia
INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('AUS001', '090000013', 'AeroLocAus', 'AeroLocAus Pty Ltd', 'Australia', 'Local');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('AUS002', '090000014', 'AeroIntAus', 'AeroIntAus Pty Ltd', 'Australia', 'Internacional');

INSERT INTO AEROLINEA (rutAerolinea, telefono, nombre, razonSocial, pais, tipoVuelo)
VALUES ('AUS003', '090000015', 'AeroAmbAus', 'AeroAmbAus Pty Ltd', 'Australia', 'Ambas');


-- Ingreso destinos

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Brasil', 'Rio de Janeiro', 6775561);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Brasil', 'São Paulo', 12325232);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Uruguay', 'Montevideo', 1709000);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Uruguay', 'Punta del Este', 15759);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Argentina', 'Buenos Aires', 3075646);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Argentina', 'Bariloche', 133500);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Australia', 'Sídney', 5421120);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('España', 'Madrid', 3274056);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('España', 'Barcelona', 1636762);

INSERT INTO DESTINO (pais, ciudad, cantidadHabitantes) 
VALUES ('Australia', 'Brisbance', 166762);


-- Ingreso avion para Uruguay
INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (1, 'UY-001', 'URU001', 'Boeing');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (2, 'UY-002', 'URU002', 'Airbus');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (3, 'UY-003', 'URU003', 'Embraer');

-- Ingreso avion para Argentina
INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (4, 'AR-001', 'ARG001', 'Boeing');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (5, 'AR-002', 'ARG002', 'Airbus');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (6, 'AR-003', 'ARG003', 'Embraer');

-- Ingreso avion para Brasil
INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (7, 'BR-001', 'BRA001', 'Boeing');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (8, 'BR-002', 'BRA002', 'Airbus');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (9, 'BR-003', 'BRA003', 'Embraer');

-- Ingreso avion para España
INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (10, 'ES-001', 'ESP001', 'Boeing');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (11, 'ES-002', 'ESP002', 'Airbus');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (12, 'ES-003', 'ESP003', 'Embraer');

-- Ingreso avion para Australia
INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (13, 'AU-001', 'AUS001', 'Boeing');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (14, 'AU-002', 'AUS002', 'Airbus');

INSERT INTO AVION (idAvion, matricula, rutAerolinea, modelo)
VALUES (15, 'AU-003', 'AUS003', 'Embraer');


-- Ingreso persona para Uruguay
INSERT INTO PASAJERO (pais, nroDoc, tipoDoc, nombreCompleto, fechaNacimiento)
VALUES ('Uruguay', 123456789, 'CI', 'Anderson Bruno', TO_DATE('1993-05-29', 'YYYY-MM-DD'));

-- Ingreso persona para Argentina
INSERT INTO PASAJERO (pais, nroDoc, tipoDoc, nombreCompleto, fechaNacimiento)
VALUES ('Argentina', 987654321, 'DNI', 'María López', TO_DATE('2000-07-15', 'YYYY-MM-DD'));

-- Ingreso persona para Brasil
INSERT INTO PASAJERO (pais, nroDoc, tipoDoc, nombreCompleto, fechaNacimiento)
VALUES ('Brasil', 112233445, 'CPF', 'Pedro da Silva', TO_DATE('2001-10-22', 'YYYY-MM-DD'));

-- Ingreso persona para España
INSERT INTO PASAJERO (pais, nroDoc, tipoDoc, nombreCompleto, fechaNacimiento)
VALUES ('España', 556677889, 'DNI', 'Carlos García', TO_DATE('1998-01-17', 'YYYY-MM-DD'));

-- Ingreso persona para Australia
INSERT INTO PASAJERO (pais, nroDoc, tipoDoc, nombreCompleto, fechaNacimiento)
VALUES ('Australia', 223344556, 'Passport', 'Emily Johnson', TO_DATE('1995-12-03', 'YYYY-MM-DD'));


-- Ingreso Pilotos

INSERT INTO PILOTO (numeroPiloto, nombre, hsVuelo, licencia)
VALUES (1, 'Alex Pérez', 5000, 'LIC001');

INSERT INTO PILOTO (numeroPiloto, nombre, hsVuelo, licencia)
VALUES (2, 'Ana Gómez', 4500, 'LIC002');

INSERT INTO PILOTO (numeroPiloto, nombre, hsVuelo, licencia)
VALUES (3, 'Carlos Rodríguez', 5500, 'LIC003');

INSERT INTO PILOTO (numeroPiloto, nombre, hsVuelo, licencia)
VALUES (4, 'Laura Fernández', 3000, 'LIC004');

INSERT INTO PILOTO (numeroPiloto, nombre, hsVuelo, licencia)
VALUES (5, 'Miguel Sánchez', 2500, 'LIC005');


-- Datos para consultas


-- Anderson Bruno Airbus 30 anos
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (2, 1, 'Uruguay', 123456789, 'CI','Brasil', 'Rio de Janeiro', TO_DATE('2023-05-20', 'YYYY-MM-DD'), 1030.00, 'Transferencia')

  -- Alex Perez 26 anos Boeing
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (1, 7, 'España', 556677889, 'DNI','Brasil', 'Rio de Janeiro', TO_DATE('2023-05-20', 'YYYY-MM-DD'), 765, 'Transferencia')

-- Maria Lopez 24 anos Boeing fuera de rango 
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (2, 7, 'Argentina', 987654321, 'DNI','Brasil', 'São Paulo', TO_DATE('2023-03-20', 'YYYY-MM-DD'), 1030.00, 'Transferencia')

-- Emily Johonson 29 anos Boeing
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (1, 7, 'Australia', 223344556, 'Passport','Brasil', 'São Paulo', TO_DATE('2023-05-20', 'YYYY-MM-DD'), 765, 'Transferencia')

-- Pedro da Silva Embraer
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (4, 3, 'Brasil', 112233445, 'CPF','Brasil', 'São Paulo', TO_DATE('2023-04-20', 'YYYY-MM-DD'), 765, 'Transferencia')

-- Pedro da Silva Boeing
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (4, 7, 'Brasil', 112233445, 'CPF','Brasil', 'São Paulo', TO_DATE('2023-05-20', 'YYYY-MM-DD'), 765, 'Transferencia')
    
    -- Anderson Bruno 1030 BRA002
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (3, 8, 'Uruguay', 123456789, 'CI', 'Australia', 'Brisbance', TO_DATE('2024-03-20', 'YYYY-MM-DD'), 1030.00, 'Transferencia')

    -- Anderson Bruno 1000 BRA002
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (3, 8, 'Uruguay', 123456789, 'CI', 'Australia', 'Brisbance', TO_DATE('2024-04-20', 'YYYY-MM-DD'), 1000.00, 'Transferencia')

    -- Maria Lopez 950 ARG002 
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (1, 5, 'Argentina', 987654321, 'DNI', 'Australia', 'Sídney', TO_DATE('2023-08-20', 'YYYY-MM-DD'), 950.00, 'Transferencia')

-- Carlos Garcia 1050 ARG002
    INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (2, 5, 'España', 556677889, 'DNI', 'Australia', 'Sídney', TO_DATE('202-03-20', 'YYYY-MM-DD'), 1050.00, 'Transferencia')

    -- Anderson Bruno 630 BRA002
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (3, 8, 'Uruguay', 123456789, 'CI', 'Australia', 'Brisbance', TO_DATE('2024-02-20', 'YYYY-MM-DD'), 630.00, 'Transferencia')

    -- Anderson Bruno 1030 BRA002
INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (3, 8, 'Uruguay', 123456789, 'CI', 'Australia', 'Brisbance', TO_DATE('2024-01-20', 'YYYY-MM-DD'), 600.00, 'Transferencia')


INSERT INTO VIAJE (numeroPiloto, idAvion, paisPasajero, nroDocPasajero, tipoDocPasajero, paisDestino, ciudadDestino, fechaViaje, importe, metodoPago) 
VALUES (3, 11, 'Uruguay', 123456789, 'CI', 'Australia', 'Brisbance', TO_DATE('2024-03-20', 'YYYY-MM-DD'), 1030.00, 'Transferencia')




