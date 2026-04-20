##### NIVEL 1

# EJERCICIO Nº 1
# A partir de los documentos adjuntos (estructura_datos y datos_introducir), importa las dos tablas.
 
## Creamos la base de datos
CREATE DATABASE IF NOT EXISTS transactions;
    USE transactions;
    
## Creamos la tabla company
CREATE TABLE IF NOT EXISTS company (
	id VARCHAR(15) PRIMARY KEY,
	company_name VARCHAR(255),
	phone VARCHAR(15),
	email VARCHAR(100),
	country VARCHAR(100),
	website VARCHAR(255)
);

## Creamos la tabla transaction
CREATE TABLE IF NOT EXISTS transaction (
	id VARCHAR(255) PRIMARY KEY,
	credit_card_id VARCHAR(15) REFERENCES credit_card(id),
	company_id VARCHAR(20), 
	user_id INT REFERENCES user(id),
	lat FLOAT,
	longitude FLOAT,
	timestamp TIMESTAMP,
	amount DECIMAL(10, 2),
	declined BOOLEAN,
	FOREIGN KEY (company_id) REFERENCES company(id) 
);

# En este punto se debe ejecutar el archivo dades_introduir para subir los datos. 

SELECT *
FROM transaction;

SELECT *
FROM company;
    
# Muestra las principales características del esquema creado y explica las diferentes tablas y variables que existen. 
# Asegúrate de incluir un diagrama que ilustre la relación entre las distintas tablas y variables.

# El esquema está compuesto por dos tablas:

# 1) Tabla company
# Contiene información sobre las empresas: id (VARCHAR, clave primaria), company_name (nombre de la empresa), phone (teléfono), email (correo electrónico), country (país), website (sitio web)
# Cada registro representa una empresa única.

# 2) Tabla transaction
# Contiene las transacciones realizadas: id (VARCHAR, clave primaria), credit_card_id (referencia a tarjeta de crédito), company_id (clave foránea → company.id), user_id (referencia a usuario)
# lat, longitude (ubicación), timestamp (fecha y hora), amount (importe), declined (booleano: 0 = aceptada, 1 = rechazada)
# Cada registro representa una transacción individual.

# Existe una relación 1:N (uno a muchos) entre las 2 tablas: company (1), transaction (N). Esto significa que: Una empresa puede tener muchas transacciones y cada transacción pertenece a una sola empresa
# La relación se establece mediante: transaction.company_id y company.id. 

SELECT *
FROM transaction;

SELECT *
FROM company;

# antes de terminar con este primer ejercicio, decido darle un nombre más descriptivo a la fk para garantizar integridad referencial, es decir proteger la relación entre las dos tablas:

ALTER TABLE transaction
DROP FOREIGN KEY transaction_ibfk_1,
ADD CONSTRAINT fk_company FOREIGN KEY (company_id) REFERENCES company(id);

# y luego verifico con:

SELECT CONSTRAINT_NAME, TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'transactions'
AND TABLE_NAME = 'transaction';

# EJERCICIO Nº 2

# Utilizando JOIN realizarás las siguientes consultas:
# Listado de los países que están realizando compras.

SELECT DISTINCT c.country AS paises
FROM company c
JOIN transaction t
ON c.id = t.company_id
WHERE c.country IS NOT NULL;

# Utilizando JOIN realizarás las siguientes consultas:
# Desde cuántos países se realizan las compras.

SELECT COUNT(DISTINCT c.country) AS num_paises
FROM company c
JOIN transaction t
ON c.id = t.company_id;

# Utilizando JOIN realizarás las siguientes consultas:
# Identifica a la compañía con la mayor media de ventas.

SELECT 
    c.company_name AS nombre_empresa,
    ROUND(AVG(t.amount),2) AS media_ventas
FROM company c
JOIN transaction t
ON c.id = t.company_id
WHERE t.declined = 0
GROUP BY c.company_name
ORDER BY media_ventas DESC
LIMIT 1;

# EJERCICIO Nº 3

# Utilizando sólo subconsultas (sin utilizar JOIN):
# Muestra todas las transacciones realizadas por empresas de Alemania.

# versión con exists

SELECT *
FROM transaction t
WHERE EXISTS (                         # Filtra las filas de transaction donde existe al menos una fila en la subconsulta que cumpla la condición
    SELECT 1 FROM company c            # forma estándar de escribir subconsultas con EXISTS
    WHERE c.id = t.company_id          # Relaciona company con transaction
    AND c.country = 'Germany'
);

# versión con IN

SELECT *
FROM transaction
WHERE company_id IN (                
    SELECT id                        
    FROM company
    WHERE country = 'Germany'
); 

# Aunque no esté requerido, hago prueba con join y veo que obtengo el mismo resultado.
                        
SELECT transaction.id, company.country                 
FROM transaction
JOIN company
ON company.id = transaction.company_id
WHERE company.country = 'Germany';

# Utilizando sólo subconsultas (sin utilizar JOIN):
# Lista las empresas que han realizado transacciones por un amount superior a la media de todas las transacciones.

# versión con EXISTS

SELECT id, company_name
FROM company c
WHERE EXISTS (
    SELECT 1
    FROM transaction t
    WHERE t.company_id = c.id
    AND  t.declined = 0
    AND t.amount > (
        SELECT AVG(amount)
        FROM transaction
    )
);

# versión con IN, que ya tenía hecha :)

SELECT id, company_name     
FROM company
WHERE id IN (
	SELECT company_id                       
	FROM transaction
    WHERE amount > (
		SELECT AVG(amount)                  
        FROM transaction
	)
);

# Utilizando sólo subconsultas (sin utilizar JOIN):
# Eliminarán del sistema las empresas que no tienen transacciones registradas, entrega el listado de estas empresas.

# versión con EXISTS

SELECT id, company_name
FROM company c
WHERE NOT EXISTS (
    SELECT 1
    FROM transaction t
    WHERE t.company_id = c.id
);

# versión con IN

SELECT id, company_name     
FROM company
WHERE id NOT IN (
	SELECT company_id                       
	FROM transaction
    WHERE company_id IS NOT NULL
);

# Con la query siguiente veo “cuántas empresas no tienen registros asociados en la tabla transaction”. Entonces mi query anterior es correcta. No está requerido, pero me gusta la idea de comprobar de otra forma.

SELECT COUNT(*)                  # Cuenta cuántas filas devuelve la consulta final.
FROM company c
WHERE NOT EXISTS (               # NOT EXISTS` significa: “selecciona las filas de `company` para las que NO exista algo en la subconsulta”
    SELECT 1                     # es solo una forma estándar de escribir subqueries con EXISTS.
    FROM transaction t
    WHERE t.company_id = c.id   # Relaciona ambas tablas
);                              # es decir que para ninguna empresa cumple “no existe transacción”  

# La query siguiente me devuelve las empresas que SÍ tienen transacciones. Y es exactamente igual al numero de empresas presentes en la tabla company. Entonces los resultados anteriores son ok.

SELECT * 
FROM company
WHERE id IN (
    SELECT company_id FROM transaction  
);

# EJERCICIO Nº 4

# Tu tarea es diseñar y crear una tabla llamada "credit_card" que almacene detalles cruciales sobre las tarjetas de crédito. 
# La nueva tabla debe ser capaz de identificar de forma única cada tarjeta y establecer una relación adecuada con las otras dos tablas ("transaction" y "company"). 
# Después de crear la tabla será necesario que ingreses la información del documento denominado "datos_introducir_credit". Recuerda mostrar el diagrama y realizar una breve descripción del mismo.

-- Creo la tabla credit_card
CREATE TABLE IF NOT EXISTS credit_card (
	id VARCHAR(15) PRIMARY KEY,
	iban VARCHAR(34),
	pan VARCHAR(19),
	pin VARCHAR(10),
	cvv VARCHAR(4),
	expiring_date DATE
);

# en este punto se debe ejecutar el archivo dades_introduir_credit para subir los datos de la tabla credit_card.

# Para poder insertar los datos, tuve que modificar el formato de la columna fecha ya que MySQL se espera el formato de fecha estilo YYYY-MM-DD pero los datos tienen el formato MM/DD/YY.
# Para arreglarlo, he cambiado el tipo de dato de expiring_date a VARCHAR en lugar de DATE. De esta forma acepta la fecha tal como viene en el archivo.

ALTER TABLE credit_card
MODIFY COLUMN expiring_date VARCHAR(10);

# Ahora, añado la clave foránea en la tabla transaction. Esto establece la relación entre transaction.credit_card_id y credit_card.id

ALTER TABLE transaction
ADD CONSTRAINT fk_credit_card
FOREIGN KEY (credit_card_id) 
REFERENCES credit_card(id);

# pensandolo bien, podría mejorar PIN y CVV. Después de verificar los valores reales del CSV con MAX(LENGTH()), he ajustado los tipos de pin a CHAR(4) y cvv a CHAR(3) para que sean más precisos.

SELECT
    MAX(LENGTH(pin)),
    MAX(LENGTH(cvv))
FROM credit_card;

ALTER TABLE credit_card
MODIFY COLUMN pin CHAR(4),
MODIFY COLUMN cvv CHAR(3);

# También creo poder mejorar expiring_date. 

UPDATE credit_card                                            # Modifica los datos de la tabla
SET expiring_date = STR_TO_DATE(expiring_date, '%m/%d/%y')    # para cada fila, convirte el valor actual de texto a fecha
WHERE id LIKE 'CcU-%';                                        # filtro por la id CcU-

UPDATE credit_card
SET expiring_date = STR_TO_DATE(expiring_date, '%m/%d/%y')
WHERE id LIKE 'CcS-%';                                        # filtro por la id CcS-

ALTER TABLE credit_card
MODIFY COLUMN expiring_date DATE;                              # Cambia el tipo de la columna de VARCHAR a DATE

# verifico el formato

SELECT expiring_date
FROM credit_card LIMIT 5;

# EJERCICIO Nº5
# El departamento de Recursos Humanos ha identificado un error en el número de cuenta asociado a su tarjeta de crédito con ID CcU-2938. 
# La información que debe mostrarse para este registro es: TR323456312213576817699999. Recuerda mostrar que el cambio se realizó.

# Primero busco el registro en Sql

SELECT *
FROM credit_card
WHERE id = 'CcU-2938';

# Modifico el registro tal y como pide el enunciado con UPDATE. 

UPDATE credit_card
SET iban = 'TR323456312213576817699999'
WHERE id = 'CcU-2938';

# Para verificar y asegurarme que el cambio se realizó correctamente, hago otro SELECT y así puedo ver que efectivamente se ha hecho:

SELECT *
FROM credit_card
WHERE id = 'CcU-2938';

# EJERCICIO Nº6
# En la tabla "transaction" ingresa una nueva transacción.

# Hago “DESCRIBE transaction;” para tener toda la información necesaria sobre los tipos de datos de la tabla

DESCRIBE transaction;

# Luego ingreso la nueva transacción. Me da error, porque la company_id b-9999 no existe en la tabla company

INSERT INTO transaction (id, credit_card_id, company_id, user_id, lat, longitude, amount, declined)
VALUES ('108B1D1D-5B23-A76C-55EF-C568E49A99DD', 'CcU-9999', 'b-9999', 9999, 829.999, -117.999, 111.11, 0);

# Para insertar la transacción, tengo que insertar los registros en las tablas correspendientes, el campo id en company y en credit_card

INSERT INTO company (id) VALUES ('b-9999');
INSERT INTO credit_card (id) VALUES ('CcU-9999');

# vuelvo a hacer el INSERT

INSERT INTO transaction (id, credit_card_id, company_id, user_id, lat, longitude, amount, declined)
VALUES ('108B1D1D-5B23-A76C-55EF-C568E49A99DD', 'CcU-9999', 'b-9999', 9999, 829.999, -117.999, 111.11, 0);

# Ahora voy a averiguar si el registro se ha insertado correctamente

SELECT * 
FROM transaction 
WHERE id = '108B1D1D-5B23-A76C-55EF-C568E49A99DD';

# EJERCICIO Nº 7
# Desde recursos humanos te solicitan eliminar la columna "pan" de la tabla credit_card. Recuerda mostrar el cambio realizado.

# Selecciono la tabla insertando el nombre después de ALTER TABLE y elimino la columna con DROP COLUMN

ALTER TABLE credit_card
DROP COLUMN pan;

# Para asegurarme de que todo haya ido bien, ejecuto DESCRIBE credit_card

DESCRIBE credit_card;

# EJERCICIO Nº 8

# Descarga los archivos CSV que encontrarás en el apartado de recursos : american_users.csv, european_users.csv, companies.csv,
# credit_cards.csv, transactions.csv. Estudia y diseña una base de datos con un esquema de estrella que contenga, 
# al menos 4 tablas de las que puedas realizar las siguientes consultas (ejercicios siguientes, es decir 9 y 10).

# Creo la base de datos

CREATE DATABASE IF NOT EXISTS transactions_estrella_db;
    USE transactions_estrella_db;

# creo la tabla users, con la columna region para no perder info ya que juntaré las tablas de american y europeans users

CREATE TABLE users (
    id VARCHAR(255) NULL,
    name VARCHAR(255) NULL,
    surname VARCHAR(255) NULL,
    phone VARCHAR(255) NULL,
    email VARCHAR(255) NULL,
    birth_date VARCHAR(255) NULL,
    country VARCHAR(255) NULL,
    city VARCHAR(255) NULL,
    postal_code VARCHAR(255) NULL,
    address VARCHAR(255) NULL,
    region VARCHAR(50) NULL
);

# voy a averiguar primero la ruta permitida por MySq

SHOW VARIABLES LIKE 'secure_file_priv';

# importo los datos de american_users

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/N1-Ex.8__ american_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','                  
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address)
SET region = 'America';

# hago 3 pequeñas consultas para verificar la importación

# Cuántos registros se importaron
SELECT COUNT(*)
FROM users;

# Ver los primeros registros
SELECT *
FROM users 
LIMIT 10;

# Verificar que region = 'America' se asignó bien
SELECT DISTINCT region
FROM users;

# importo los datos de european_users

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/N1.Ex.8__ european_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','                  
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address)
SET region = 'Europe';

# hago 3 pequeñas consultas para verificar la importación

SELECT COUNT(*)
FROM users;

SELECT *
FROM users
LIMIT 10;

SELECT DISTINCT region
FROM users;

# Hago una consulta más, por si las moscas: veo que no hay IDs duplicados, los datos están limpios

SELECT id, COUNT(*) 
FROM users 
GROUP BY id 
HAVING COUNT(*) > 1;

# ahora creo la tabla de companies

CREATE TABLE companies (
    company_id VARCHAR(255) NULL,
    company_name VARCHAR(255) NULL,
    phone VARCHAR(255) NULL,
    email VARCHAR(255) NULL,
    country VARCHAR(255) NULL,
    website VARCHAR(255) NULL
);

# ahora subo los datos de companies

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/N1.Ex.8__ companies.csv'
INTO TABLE companies
FIELDS TERMINATED BY ','                  
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(company_id, company_name, phone, email, country, website);

# verifico que los datos se hayan subido bien

SELECT COUNT(*)
FROM companies;

SELECT *
FROM companies
LIMIT 10;

SELECT *
FROM companies;

# ahora creo la tabla de credit_cards

CREATE TABLE credit_cards (
    id VARCHAR(255) NULL,
    user_id VARCHAR(255) NULL,
    iban VARCHAR(255) NULL,
    pan VARCHAR(255) NULL,
    pin VARCHAR(255) NULL,
    cvv VARCHAR(255) NULL,
    track1 VARCHAR(255) NULL,
    track2 VARCHAR(255) NULL,
    expiring_date VARCHAR(255) NULL
);

# ahora subo los datos de credit_cards

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/N1.Ex.8__ credit_cards.csv'
INTO TABLE credit_cards
FIELDS TERMINATED BY ','                  
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, user_id, iban, pan, pin, cvv, track1, track2, expiring_date);

# antes de seguir, en este caso también verifico que los datos se hayan subido bien:

SELECT COUNT(*)
FROM credit_cards;

SELECT *
FROM credit_cards LIMIT 10;

# ahora creo la tabla de transactions

CREATE TABLE transactions (
    id VARCHAR(255) NULL,
    card_id VARCHAR(255) NULL,
    business_id VARCHAR(255) NULL,
    timestamp VARCHAR(255) NULL,
    amount VARCHAR(255) NULL,
    declined VARCHAR(255) NULL,
    product_ids VARCHAR(255) NULL,
    user_id VARCHAR(255) NULL,
    lat VARCHAR(255) NULL,
    longitude VARCHAR(255) NULL
);

# subo los dato de transactions, esta vez con separador ; (diferente respeto a los anteriores)

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/N1.Ex.8__ transactions.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ';'                  
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, card_id, business_id, timestamp, amount, declined, product_ids, user_id, lat, longitude);

# verifico que los dato se hayan importado correctamente

SELECT COUNT(*)
FROM transactions;

SELECT *
FROM transactions
LIMIT 10;

# ahora sigo con la definición de los tipos de datos, empiezo por users

SELECT *
FROM users;

# como no es posible añadir la PK si hay NULLs en el id,  primero me aseguro que sea todo ok

SELECT COUNT(*)
FROM users
WHERE id IS NULL;

# todo ok, sigo con la definición de los tipos de datos

ALTER TABLE users
MODIFY id VARCHAR(10) NOT NULL,
MODIFY name VARCHAR(50),
MODIFY surname VARCHAR(50),
MODIFY phone VARCHAR(20),
MODIFY email VARCHAR(100),
MODIFY birth_date VARCHAR(20),  
MODIFY country VARCHAR(50),
MODIFY city VARCHAR(50),
MODIFY postal_code VARCHAR(15),
MODIFY address VARCHAR(150),
MODIFY region VARCHAR(20);

# ahora defino la PK

ALTER TABLE users
ADD PRIMARY KEY (id);

# Con DESCRIBE users, puedo averiguar que todos los campos sean de los tipos correctos

DESCRIBE users;

# sigo con la tabla companies

SELECT *
FROM companies;

ALTER TABLE companies
MODIFY company_id VARCHAR(10) NOT NULL,
MODIFY company_name VARCHAR(100),
MODIFY phone VARCHAR(20),
MODIFY email VARCHAR(100),
MODIFY country VARCHAR(50),
MODIFY website VARCHAR(150);

# ahora defino la PK

ALTER TABLE companies
ADD PRIMARY KEY (company_id);

# En este caso también, miro que todos los campos sean correctos:

DESCRIBE companies;

# sigo con credit_cards

SELECT *
FROM credit_cards;

# me aseguro de la maxíma y minima longitud de algunos campos sobre los que tenía dudas

SELECT MAX(LENGTH(cvv)), MIN(LENGTH(cvv)) 
FROM credit_cards;

SELECT MAX(LENGTH(pan)), MIN(LENGTH(pan)) 
FROM credit_cards;

SELECT MAX(LENGTH(track1)), MAX(LENGTH(track2))
FROM credit_cards;

# sigo con la definición de los tipos de datos

ALTER TABLE credit_cards
MODIFY id VARCHAR(10) NOT NULL,
MODIFY user_id VARCHAR(10),
MODIFY iban VARCHAR(34),
MODIFY pan VARCHAR(19),
MODIFY pin CHAR(4),           
MODIFY cvv CHAR(3),           
MODIFY track1 VARCHAR(55),           
MODIFY track2 VARCHAR(55),    
MODIFY expiring_date VARCHAR(10);   

# sigo con la PK

ALTER TABLE credit_cards
ADD PRIMARY KEY (id);

#  en este caso también, averiguo que todos los campos sean correctos

DESCRIBE credit_cards;

# Sigo con transactions

SELECT *
FROM transactions;

# me aseguro de la maxíma y minima longitud de algunos campos sobre los que tenía dudas

SELECT MAX(LENGTH(product_ids))
FROM transactions;

SELECT MAX(LENGTH(longitude)), MIN(longitude), MAX(longitude) 
FROM transactions;

# sigo con la definición de los tipos de datos

ALTER TABLE transactions
MODIFY id VARCHAR(50) NOT NULL,
MODIFY card_id VARCHAR(10),
MODIFY business_id VARCHAR(10),
MODIFY timestamp DATETIME,             
MODIFY amount DECIMAL(10,2),
MODIFY declined TINYINT,
MODIFY product_ids VARCHAR(20),       
MODIFY user_id VARCHAR(10),
MODIFY lat DECIMAL(18,15),
MODIFY longitude DECIMAL(20,15);

# Añado PK y FK: 

ALTER TABLE transactions
ADD PRIMARY KEY (id),
ADD FOREIGN KEY (card_id) REFERENCES credit_cards(id),               # con esto le decimos: 1 credit_cards.id puede aparecer N veces en transactions
ADD FOREIGN KEY (business_id) REFERENCES companies(company_id),
ADD FOREIGN KEY (user_id) REFERENCES users(id);

# Y en este caso también, averiguo que todos los campos sean correctos:

DESCRIBE transactions;

# EJERCICIO Nº 9
# Realiza una subconsulta que muestre a todos los usuarios con más de 80 transacciones utilizando al menos 2 tablas.

# versión con EXISTS 

SELECT *
FROM users u
WHERE EXISTS (
    SELECT 1
    FROM transactions t
    WHERE t.user_id = u.id
    GROUP BY t.user_id
    HAVING COUNT(*) > 80
);

# versión con IN

SELECT *
FROM users
WHERE id IN (
	SELECT user_id
    FROM transactions
    GROUP BY user_id
    HAVING COUNT(*) > 80
);

# EJERCICIO Nº 10
# Muestra la media de amount por IBAN de las tarjetas de crédito en la compañía Donec Ltd., utiliza por lo menos 2 tablas.

SELECT cc.iban, ROUND(AVG(amount),2) AS amount_por_iban
FROM transactions t
JOIN credit_cards cc
ON t.card_id = cc.id
JOIN companies c
ON t.business_id = c.company_id
WHERE c.company_name = 'Donec Ltd'
GROUP BY cc.iban
ORDER BY amount_por_iban DESC;

##### NIVEL 2

# EJERCICIO Nº 1
# Identifica los cinco días en los que se generó la mayor cantidad de ingresos en la empresa por ventas. Muestra la fecha de cada transacción junto con el total de las ventas.

SELECT DATE(timestamp) AS día, ROUND(SUM(amount),2) AS cantidad_max_ingresos_por_dia     # Uso DATE para extraer solo la fecha delcampo TIMESTAMP
FROM transactions
WHERE declined = 0                                                                       # para excluir las transacciones declinadas 
GROUP BY DATE(timestamp)
ORDER BY cantidad_max_ingresos_por_dia DESC
LIMIT 5;

SELECT CAST(timestamp AS DATE) AS día, SUM(amount) AS total_ingresos            # otra forma para extraer solo la fecha delcampo TIMESTAMP. Prefiero la anterior, me parece más limpia
FROM transactions
WHERE declined = 0
GROUP BY CAST(timestamp AS DATE)
ORDER BY total_ingresos DESC
LIMIT 5;

SELECT CAST(timestamp AS DATE) AS día, SUM(amount) AS total_ingresos           # sin WHERE declined = 0. Da el mismo resultado, pero considero la versión anterior conceptualmente más correcta
FROM transactions
GROUP BY CAST(timestamp AS DATE)
ORDER BY total_ingresos DESC
LIMIT 5;

# EJERCICIO Nº 2
# Presenta el nombre, teléfono, país, fecha y amount, de aquellas empresas que realizaron transacciones con un valor comprendido entre 350 y 400 euros y en alguna de estas fechas: 
# 29 de abril de 2015, 20 de julio de 2018 y 13 de marzo de 2024. Ordena los resultados de mayor a menor cantidad.

SELECT c.company_name AS nombre_empresa, c.phone AS telefono, c.country AS pais, DATE(t.timestamp) AS fecha, ROUND(t.amount, 2) AS valor_transaccion
FROM companies c
JOIN transactions t
ON c.company_id = t.business_id
WHERE t.amount BETWEEN 350 AND 400
AND DATE(t.timestamp) IN ('2015-04-29', '2018-07-20', '2024-03-13')
ORDER BY t.amount DESC;

# EJERCICIO Nº 3
# Necesitamos optimizar la asignación de los recursos y dependerá de la capacidad operativa que se requiera, por lo que te piden la información sobre la cantidad de transacciones que realizan las empresas,
# pero el departamento de recursos humanos es exigente y quiere un listado de las empresas en las que especifiques si tienen más de 400 transacciones o menos.

# Creo que la clave del enunciado está en la palabra "especifiques" — no solo pide filtrar, pide etiquetar cada empresa indicando a qué grupo pertenece.
# Eso sugiere usar un CASE WHEN en el SELECT.

# El CASE WHEN es básicamente el if/else de SQL. SQL evalúa las condiciones en orden, de arriba a abajo. Si ninguna se cumple, devuelve el ELSE.
# Para cada empresa, SQL cuenta sus transacciones y pregunta:
# ¿Es mayor que 4? >> etiqueta "Más de 400"
# ¿Es menor que 4? >> etiqueta "Menos de 400"
# ¿Ninguna de las anteriores? >> solo puede ser exactamente 400

SELECT 
    c.company_id,
    c.company_name AS nombre_empresa,
    COUNT(t.id) AS cantidad_transacciones,
    CASE 
        WHEN COUNT(t.id) > 400 THEN 'Más de 400 transacciones'
        WHEN COUNT(t.id) < 400 THEN 'Menos de 400 transacciones'
        ELSE 'Exactamente 400 transacciones'
    END AS categoria
FROM transactions t
JOIN companies c 
ON c.company_id = t.business_id
GROUP BY c.company_id
ORDER BY cantidad_transacciones DESC;

# en seguida otra posible consulta, pero con el having. Considero más completa la versión anterior, porque muestra  las empresas con más o menos de 400 etiquetando a qué grupo pertenecen

SELECT COUNT(transactions.id) AS Cantidad_Transacciones, companies.company_id, companies.company_name AS Nombre_Empresa
FROM transactions 
JOIN companies
ON companies.company_id = transactions.business_id
GROUP BY companies.company_id
HAVING Cantidad_Transacciones > 400 OR Cantidad_Transacciones < 400
ORDER BY Cantidad_Transacciones;

# EJERCICIO Nº 4
# Elimina de la tabla transacción el registro con ID 000447FE-B650-4DCF-85DE-C7ED0EE1CAAD de la base de datos.

# antes de borrar el registro, he ejecutado la siguiente consulta para comprobar:

SELECT *
FROM transactions
WHERE transactions.id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

# lo borro

DELETE FROM transactions
WHERE transactions.id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

# luego he ejectuado la misma consulta para verificar si se eliminó, y efectivamente me da 0 rows:

SELECT *
FROM transactions
WHERE transactions.id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

# EJERCICIO Nº 5
# La sección de marketing desea tener acceso a información específica para realizar análisis y estrategias efectivas. Se ha solicitado crear una vista que proporcione detalles clave
# sobre las compañías y sus transacciones. Será necesaria que crees una vista llamada VistaMarketing que contenga la siguiente información: 
# Nombre de la compañía. Teléfono de contacto. País de residencia. Media de compra realizado por cada compañía. Presenta la vista creada, ordenando los datos de mayor a menor promedio de compra.

CREATE VIEW VistaMarketing AS
SELECT c.company_name AS nombre_empresa, c.phone AS telefono_de_contacto, c.country AS pais, ROUND(AVG(t.amount),2) AS media_de_compra
FROM companies c
JOIN transactions t
ON c.company_id = t.business_id
GROUP BY c.company_id
ORDER BY AVG(t.amount) DESC;

# Con la revisión, me he dado cuenta de que aquí debería haber incluido WHERE t.declined = 0. Voy a modificar la vista existente con el siguiente código:

CREATE OR REPLACE VIEW VistaMarketing AS
SELECT c.company_name AS nombre_empresa, c.phone AS telefono_de_contacto,  c.country AS pais, ROUND(AVG(t.amount),2) AS media_de_compra
FROM companies c
JOIN transactions t ON c.company_id = t.business_id
WHERE t.declined = 0
GROUP BY c.company_id
ORDER BY media_de_compra DESC;

SELECT * FROM VistaMarketing LIMIT 5;

##### NIVEL 3

# EJERCICIO Nº 1
# Crea una nueva tabla que refleje el estado de las tarjetas de crédito basado en si las tres últimas transacciones han sido declinadas entonces es inactivo, si al menos una no es rechazada entonces es activo. 
# Partiendo de esta tabla responde: ¿Cuántas tarjetas están activas?

# primero creo la tabla:

CREATE TABLE estado_tarjetas AS
SELECT card_id,
    CASE 
        WHEN SUM(declined) = 3 THEN 'Inactiva'                                                 # si las últimas 3 transacciones están declinadas = inactiva
        ELSE 'Activa'                                                                          # si al menos una NO está declinada = activa
    END AS estado                                                                              # nombre columna
FROM (
    SELECT card_id, declined, timestamp,
        ROW_NUMBER() OVER (PARTITION BY card_id ORDER BY timestamp DESC) AS num_transaccion    # contador de transacciones por orden temporal
    FROM transactions
) AS ultimas_transacciones
WHERE num_transaccion <= 3                                                                     # nos quedamos solo con las 3 últimas de cada tarjeta
GROUP BY card_id;

# ROW_NUMBER() asigna un número único a cada fila. opera sobre un conjunto de filas relacionadas.
# OVER le dice a ROW_NUMBER() cómo numerar las filas. Sin OVER no funciona. 
# PARTITION BY card_id: Reinicia el contador para cada tarjeta
# ORDER BY timestamp DESC: Dentro de cada grupo (tarjeta), ordena de más reciente a más antigua:

# Luego ejecuto este código para contestar a la pregunta: ¿Cuántas tarjetas están activas? Respuesta: las tarjetas activas son 4995.

SELECT COUNT(*) AS tarjetas_activas
FROM estado_tarjetas
WHERE estado = 'Activa';

# EJERCICIO Nº 2
# Crea una tabla con la que podamos unir los datos del nuevo archivo products.csv con la base de datos creada, teniendo en cuenta que desde transaction tienes product_ids. 
# Genera la siguiente consulta: Necesitamos conocer el número de veces que se ha vendido cada producto.

# Primero creo la tabla products

CREATE TABLE products (
    id VARCHAR(20) NULL,                   # por coherencia con las demás tablas
    product_name VARCHAR(50) NULL,
    price VARCHAR(20) NULL,                # no puede ser númerico porque veo el simbulo $ en el CSV
    colour VARCHAR(50) NULL,
    weight DECIMAL(5,2) NULL,              # en el CSV hay decimals, con INT los perderíamos
    warehouse_id VARCHAR(20) NULL
);

# Subo los datos
# nota: en MySQL siempre se usa / para las rutas

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/N3.Ex.2__ products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','                  
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, product_name, price, colour, weight, warehouse_id);

# ejecuto estos codigos para averiguar que los datos se hayan subido bien

SELECT COUNT(*)
FROM products;

SELECT *
FROM products LIMIT 10;

# ahora que sé que los datos se han subido bien, los voy a "definir" mejor:

ALTER TABLE products
MODIFY id VARCHAR(20) NOT NULL,
MODIFY product_name VARCHAR(50) NULL,
MODIFY price VARCHAR(20) NULL,
MODIFY colour VARCHAR(50) NULL,
MODIFY weight DECIMAL(5,2) NULL,
MODIFY warehouse_id VARCHAR(20) NULL;

# defino la PK

ALTER TABLE products
ADD PRIMARY KEY (id);

# miro si todos los campos son correctos

DESCRIBE products;

# Creo la tabla transaction_products con una fila por cada producto de cada transacción:

CREATE TABLE transaction_products AS          # creo la tabla
SELECT 
    transactions.id AS transaction_id,        # transaction_id es el nombre de la columna en la nueva tabla transaction_products 
    productos_expandidos.product_id           # Selecciona el product_id que genera JSON_TABLE
FROM transactions
JOIN JSON_TABLE(
    CONCAT('["', REPLACE(transactions.product_ids, ', ', '","'), '"]'),     # Convierte '6, 12, 100' en ["6","12","100"]
    '$[*]' COLUMNS(product_id VARCHAR(20) PATH '$')                         # Explota el array en filas separadas
) AS productos_expandidos;                                                  

SELECT * 
FROM transaction_products;

# Ahora creo las relaciones:

ALTER TABLE transaction_products
ADD FOREIGN KEY (transaction_id) REFERENCES transactions(id),   # transaction_products.transaction_id se une a transactions.id
ADD FOREIGN KEY (product_id) REFERENCES products(id);           # transaction_products.product_id se une a products.id

# transaction_products.transaction_id = FK que apunta a transactions.id
# transaction_products.product_id = FK que apunta a products.id

# antes de definir la pk, me aseguro de que no haya dublicados transaction_id + product_id. Así confirmamos que confirmamos que la combinación es siempre única y la PK correcta

SELECT transaction_id, product_id, COUNT(*) 
FROM transaction_products
GROUP BY transaction_id, product_id
HAVING COUNT(*) > 1;

# Añado la PK compuesta

ALTER TABLE transaction_products
ADD PRIMARY KEY (transaction_id, product_id);

DESCRIBE transaction_products;

# Y para terminar, para saber el número de veces que se ha vendido cada producto:

SELECT p.id, p.product_name, COUNT(*) AS veces_vendido
FROM transaction_products tp
JOIN products p ON tp.product_id = p.id
JOIN transactions t ON tp.transaction_id = t.id
WHERE t.declined = 0
GROUP BY p.id, p.product_name
ORDER BY veces_vendido DESC;

