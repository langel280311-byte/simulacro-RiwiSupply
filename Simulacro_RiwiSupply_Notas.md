# Simulacro RiwiSupply — Notas de Apoyo (40 preguntas)

> Apuntes de estudio para la prueba de desempeño de Bases de Datos Relacionales (Módulo 4, Riwi).
> Esquema de referencia (Sección 6 del simulacro):
> ```
> riwi_cities        (id, name, department)
> riwi_suppliers     (id, name, nit, email, city_id → riwi_cities)
> riwi_categories    (id, name, description)
> riwi_products      (id, name, unit_price, unit_of_measure, stock, category_id → riwi_categories)
> riwi_warehouses    (id, name, city, address, manager_name)
> riwi_purchases     (id, purchase_date, supplier_id → riwi_suppliers, total_amount)
> riwi_purch_detail  (id, purchase_id → riwi_purchases, product_id → riwi_products, quantity, unit_price)
> riwi_inv_movs      (id, movement_date, movement_type, quantity, product_id → riwi_products, warehouse_id → riwi_warehouses)
> ```

## Sección 1 · Conceptos Fundamentales (10 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 1 | **B** | PK = identifica de forma única cada fila, no admite NULL ni duplicados. |
| 2 | **C** | `NOT NULL` obliga a que la columna siempre tenga valor. |
| 3 | **C** | Una columna que referencia la PK de otra tabla es FOREIGN KEY. |
| 4 | **B** | UNIQUE admite un NULL y puede haber varias por tabla; PRIMARY KEY no admite NULL y solo hay una por tabla. |
| 5 | **C** | `ON DELETE CASCADE` borra automáticamente los registros hijos al borrar el padre. |

## Sección 2 · Normalización (15 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 6 | **C** | 1FN = valores atómicos, sin grupos repetitivos. (Ojo: B describe 2FN, no 1FN.) |
| 7 | **D** | Que un proveedor tenga el nombre escrito de varias formas es un problema de **calidad de datos**, no de forma normal. |
| 8 | **C** | `id_registro → id_proveedor → ciudad_proveedor` es dependencia transitiva → viola 3FN. Se resuelve creando `riwi_suppliers` con la ciudad como atributo propio. |
| 10 | **B** | `riwi_purchases(id, fecha, supplier_id→FK, product_id→FK, unit_price, quantity)` — solo FKs, sin atributos "prestados" de otras tablas. |

**Pregunta 9 — Ejercicio de normalización**

Tabla original: id_reg, nombre_proveedor, ciudad_proveedor, nombre_producto, categoria, unidad_medida, precio_unit, cantidad. PK = `id_reg` (simple).

- **(a) 1FN:** se cumple. Todas las celdas tienen un único valor atómico; los formatos inconsistentes (mayúsculas/tildes) son calidad de datos, no violación de 1FN.
- **(b) 2FN:** no aplica ningún problema — la PK es simple (`id_reg`), y las dependencias parciales solo existen con PK compuesta. Si se cumple 1FN, 2FN se cumple automáticamente.
- **(c) 3FN — dependencias transitivas encontradas:**
  - `id_reg → nombre_proveedor → ciudad_proveedor`
  - `id_reg → nombre_producto → categoria`
  - `id_reg → nombre_producto → unidad_medida`
- **(d) Esquema final normalizado:**
```
riwi_cities(id_city PK, name)
riwi_suppliers(id_supplier PK, name, city_id FK→riwi_cities)
riwi_categories(id_category PK, name)
riwi_products(id_product PK, name, category_id FK→riwi_categories, unit_of_measure)
riwi_purchases(id_purchase PK, supplier_id FK→riwi_suppliers,
               product_id FK→riwi_products, unit_price, quantity)
```

## Sección 3 · Modelo Entidad-Relación (10 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 11 | **B** | Un proveedor en muchas compras, cada compra un solo proveedor → 1:N. |
| 12 | **C** | Producto en muchas compras y compra con muchos productos → N:M, se resuelve con tabla intermedia `riwi_purchase_details`. |
| 13 | **B** | Se necesita `riwi_inventory_movements` con tipo, cantidad y fecha. |
| 14 | **B** | Bodega con un único responsable y responsable a cargo de una sola bodega → 1:1. |

**Pregunta 15 — MER completo**
```
riwi_cities         —[1:N]— riwi_suppliers   (una ciudad tiene muchos proveedores)
riwi_cities         —[1:N]— riwi_warehouses  (una ciudad tiene muchas bodegas)
riwi_categories     —[1:N]— riwi_products    (una categoría tiene muchos productos)
riwi_suppliers      —[1:N]— riwi_purchases   (un proveedor tiene muchas compras)
riwi_purchases      —[1:N]— riwi_inventory_movements (opcional, si el movimiento viene de una compra)
riwi_warehouses     —[1:N]— riwi_inventory_movements
riwi_products       —[1:N]— riwi_inventory_movements
```
Atributos clave: cada entidad tiene su `id` como PK; las FK son las que aparecen en el esquema de referencia arriba.

## Sección 4 · DDL (15 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 16 | **B** | `ALTER TABLE ... ADD COLUMN ...` — no existe `CREATE COLUMN`. |
| 17 | **B** | `city_id INT REFERENCES riwi_cities(id)` es una FK. |
| 20 | **A** | PK compuesta `(purchase_id, product_id)` con ambas FK es la forma correcta de modelar N:M. |

**Pregunta 18 — DDL de las 3 tablas**
```sql
CREATE TABLE riwi_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE riwi_products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    unit_of_measure VARCHAR(30) NOT NULL,
    category_id INT NOT NULL REFERENCES riwi_categories(id),
    stock INT DEFAULT 0
);

CREATE TABLE riwi_warehouses (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    city VARCHAR(100) NOT NULL,
    address TEXT,
    manager_name VARCHAR(100) NOT NULL
);
```

**Pregunta 19 — ALTER / DROP**
```sql
ALTER TABLE riwi_suppliers ADD COLUMN email VARCHAR(120) UNIQUE;

ALTER TABLE riwi_warehouses ALTER COLUMN address TYPE TEXT;

DROP TABLE IF EXISTS riwi_temp_data;
```

## Sección 5 · DML (10 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 21 | **B** | Violar UNIQUE en un INSERT lanza `unique_violation`, no inserta ni actualiza. |

**Pregunta 22 — INSERT completo**
```sql
INSERT INTO riwi_suppliers (name, nit, city_id, email)
VALUES ('TecnoPartes Ltda', '700345678-5', 3, 'tecnopartes@empresa.com');

INSERT INTO riwi_products (name, unit_price, unit_of_measure, category_id, stock)
VALUES ('Tornillo hexagonal 1/2 pulgada', 1200.00, 'UNIDAD', 1, 100);

INSERT INTO riwi_purchases (supplier_id, purchase_date, total_amount)
SELECT s.id, CURRENT_DATE, 1200.00 * 50
FROM riwi_suppliers s
WHERE s.nit = '700345678-5';
```
> Nota: comillas simples `'...'` para strings, comillas dobles solo para identificadores. Usa siempre el prefijo `riwi_` en tabla/columnas.

**Pregunta 23 — UPDATE / DELETE**
```sql
-- 1. Actualizar email y nombre del proveedor id = 2
UPDATE riwi_suppliers
SET email = 'nuevo_email@distribuidora.com',
    name  = 'Distribuidora Electrónica Medellín'
WHERE id = 2;

-- 2. Restar 10 al stock del producto id = 3, solo si stock actual >= 10
UPDATE riwi_products
SET stock = stock - 10
WHERE id = 3 AND stock >= 10;

-- 3. Eliminar movimientos tipo EGRESO antes del 1 de enero de 2023
DELETE FROM riwi_inv_movs
WHERE movement_type = 'EGRESO' AND movement_date < '2023-01-01';

-- 4. Eliminar proveedor id = 99 solo si no tiene compras asociadas
DELETE FROM riwi_suppliers
WHERE id = 99
  AND id NOT IN (SELECT supplier_id FROM riwi_purchases);
```

## Sección 6 · Consultas SQL (25 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 24 | **B** | LEFT JOIN trae todo lo de la izquierda + coincidencias; INNER JOIN solo coincidencias en ambas. |
| 31 | **B** | `LEFT JOIN ... WHERE m.id IS NULL` encuentra productos sin movimiento. `NOT IN` (opción C) falla si hay NULLs en la subconsulta. |
| 33 | **B** | `HAVING` filtra grupos ya agregados por `GROUP BY`; `WHERE` filtra filas antes de agrupar. |

**Pregunta 25 — Stock por producto**
```sql
SELECT p.name AS producto, c.name AS categoria, p.unit_of_measure, p.stock
FROM riwi_products p
JOIN riwi_categories c ON c.id = p.category_id
ORDER BY p.stock ASC;
```

**Pregunta 26 — Movimientos por bodega**
```sql
SELECT w.name AS bodega, m.movement_type, COUNT(*) AS total_movimientos
FROM riwi_inv_movs m
JOIN riwi_warehouses w ON w.id = m.warehouse_id
GROUP BY w.name, m.movement_type
HAVING COUNT(*) > 5
ORDER BY w.name, m.movement_type;
```

**Pregunta 27 — Total comprado por proveedor (incluye sin compras)**
```sql
SELECT s.name AS proveedor, ci.name AS ciudad,
       COUNT(pu.id) AS numero_compras,
       COALESCE(SUM(pu.total_amount), 0) AS valor_total
FROM riwi_suppliers s
LEFT JOIN riwi_cities ci ON ci.id = s.city_id
LEFT JOIN riwi_purchases pu ON pu.supplier_id = s.id
GROUP BY s.name, ci.name
ORDER BY valor_total DESC;
```

**Pregunta 28 — Producto más comprado**
```sql
SELECT p.name, SUM(pd.quantity) AS total_comprado
FROM riwi_purch_detail pd
JOIN riwi_products p ON p.id = pd.product_id
GROUP BY p.name
ORDER BY total_comprado DESC
LIMIT 1;
```

**Pregunta 29 — Valor total del inventario por bodega**
```sql
SELECT w.name AS bodega, w.city AS ciudad,
       SUM(
         (CASE WHEN m.movement_type = 'ENTRADA' THEN m.quantity ELSE -m.quantity END)
         * p.unit_price
       ) AS valor_total_inventario
FROM riwi_inv_movs m
JOIN riwi_products p   ON p.id = m.product_id
JOIN riwi_warehouses w ON w.id = m.warehouse_id
GROUP BY w.name, w.city
HAVING SUM(
         (CASE WHEN m.movement_type = 'ENTRADA' THEN m.quantity ELSE -m.quantity END)
         * p.unit_price
       ) > 500000
ORDER BY valor_total_inventario DESC;
```

**Pregunta 30 — Subconsulta correlacionada (proveedores sobre el promedio)**
```sql
SELECT s.name, SUM(pu.total_amount) AS total_comprado
FROM riwi_suppliers s
JOIN riwi_purchases pu ON pu.supplier_id = s.id
GROUP BY s.name
HAVING SUM(pu.total_amount) > (
    SELECT AVG(total_por_proveedor)
    FROM (
        SELECT SUM(total_amount) AS total_por_proveedor
        FROM riwi_purchases
        GROUP BY supplier_id
    ) sub
);
```

**Pregunta 32 — Categorías con precio promedio > $10.000**
```sql
SELECT c.name AS categoria, COUNT(p.id) AS num_productos, AVG(p.unit_price) AS precio_promedio
FROM riwi_categories c
JOIN riwi_products p ON p.category_id = c.id
GROUP BY c.name
HAVING AVG(p.unit_price) > 10000
ORDER BY precio_promedio DESC;
```

## Sección 7 · Vistas y Transacciones (10 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 34 | **B** | Una VIEW es una consulta almacenada que actúa como tabla virtual (no copia física de datos). |
| 37 | **B** | `ROLLBACK` deshace toda la transacción; `ROLLBACK TO SAVEPOINT` deshace solo hasta ese punto, la transacción sigue activa. |

**Pregunta 35 — Vista**
```sql
CREATE VIEW vw_riwi_stock_by_product AS
SELECT p.name AS producto, c.name AS categoria, p.unit_of_measure, p.stock
FROM riwi_products p
JOIN riwi_categories c ON c.id = p.category_id;
```

**Pregunta 36 — Bloque de transacción**
```sql
BEGIN;

SAVEPOINT sp_before_supplier;

INSERT INTO riwi_suppliers (name, nit)
VALUES ('Metales del Pacífico Ltda', '950111222-3');

SAVEPOINT sp_before_product;

-- Intento de insertar producto asociado.
-- Si el producto ya existe, se simula el rollback al savepoint anterior:
-- ROLLBACK TO SAVEPOINT sp_before_product;

COMMIT;
```

## Sección 8 · Detección de Errores de Modelado (5 pts)

| # | Respuesta | Por qué |
|---|---|---|
| 38 | **B** | Falta PRIMARY KEY y la tabla contiene atributos de otras entidades (supplier, product, category) en vez de FKs — viola normalización. |
| 39 | **C** | `riwi_warehouses (1) ─── (1) riwi_inv_movs` es incorrecto: una bodega tiene muchos movimientos → debería ser 1:N. |

**Pregunta 40 — Errores del script y corrección**

Errores encontrados:
1. `id INT` sin PRIMARY KEY → debe ser `SERIAL PRIMARY KEY`.
2. Typo `FOREING KEY` → `FOREIGN KEY`.
3. Referencia a tabla `riwi_product` (singular) cuando la tabla real es `riwi_products` (plural).
4. El `INSERT` tiene la sintaxis invertida: escribe una lista de columnas después de `VALUES` en vez de después de `INTO`.
5. La cláusula `HAVING movement_type = 'ENTRADA'` es redundante/inválida: ya se filtró en `WHERE` y `movement_type` no está agregado ni en el `GROUP BY`.
6. `ORDER warehouse_id` — falta la palabra `BY`, y además `warehouse_id` no existe en el resultado de esta consulta agregada.

Script corregido:
```sql
CREATE TABLE riwi_inventory_movements (
    id SERIAL PRIMARY KEY,
    movement_date DATE NOT NULL,
    movement_type VARCHAR(10) NOT NULL CHECK (movement_type IN ('ENTRADA','SALIDA')),
    quantity INT NOT NULL,
    product_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES riwi_products(id),
    FOREIGN KEY (warehouse_id) REFERENCES riwi_warehouses(id)
);

INSERT INTO riwi_inventory_movements (movement_date, movement_type, quantity, product_id, warehouse_id)
VALUES ('2024-01-15', 'ENTRADA', 50, 1, 2);

SELECT product_id, SUM(quantity) AS total_entradas
FROM riwi_inventory_movements
WHERE movement_type = 'ENTRADA'
GROUP BY product_id
ORDER BY product_id;
```

---

## Errores propios a repasar antes del examen real

Con base en cómo resolví el simulacro, estos son los puntos débiles a reforzar:

- **1FN vs 2FN**: 1FN es atomicidad (una celda, un valor). 2FN es sobre dependencias parciales, y **solo aplica si la PK es compuesta**.
- **Calidad de datos ≠ forma normal**: que un mismo dato esté escrito de formas distintas es un problema de estandarización de texto, no de estructura relacional.
- **`ALTER TABLE ... ADD COLUMN ...`**: la sintaxis correcta siempre lleva `ADD COLUMN` explícito, nunca paréntesis estilo `CREATE TABLE`.
- **Comillas en SQL**: simples `'texto'` para valores, dobles `"identificador"` solo para nombres de tabla/columna.
- **Nomenclatura del ejercicio**: usar siempre el prefijo `riwi_` y los nombres de columna en inglés tal como los define el esquema de referencia.
