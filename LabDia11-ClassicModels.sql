-- Ejercicio 1
-- Contactos de oficina: Tiene una tabla que contiene los códigos de oficina y sus números de teléfono asociados.
SELECT officeCode, phone FROM offices;

-- Detectives de correo electrónico: ¿Puede identificar a los empleados cuyas direcciones de correo electrónico terminan en “.es”?
SELECT firstname, lastname, email
FROM employees
WHERE email LIKE '%.es';

-- Estado de confusión: descubra qué clientes carecen de información estatal en sus registros
SELECT customerNumber, customerName, state
FROM customers
WHERE state IS NULL;

-- Grandes gastadores: busquemos pagos que superen los $20.000.
SELECT customerNumber, checkNumber, amount
FROM payments
WHERE amount > 20000;

-- Grandes gastadores de 2005: Ahora, acote la lista aún más y busque los pagos mayores a $20,000 que se realizaron en el año 2005.
SELECT customerNumber, checkNumber, amount
FROM payments
WHERE amount > 20000 AND YEAR(paymentDate) = 2005;

-- Detalles distintos: busque y muestre solo las filas únicas de la tabla “orderdetails” en función de la columna “productcode”.
SELECT DISTINCT productCode FROM orderdetails;

-- Estadísticas globales de compradores: por último, cree una tabla que muestre el recuento de compras realizadas por país.
SELECT c.country, COUNT(o.orderNumber) AS pedidos_totales
FROM customers c
JOIN orders o ON c.customerNumber = o.customerNumber
GROUP BY c.country;

-- Ejercicio 2
-- Descripción de línea de producto más larga: descubramos qué línea de producto tiene la descripción de texto más larga.
SELECT productLine, CHAR_LENGTH(textDescription) AS len, textDescription
FROM productlines
ORDER BY len DESC
LIMIT 1;

-- Recuento de clientes de oficina: ¿Puede determinar el número de clientes asociados a cada oficina?
SELECT o.officeCode, o.city, COUNT(DISTINCT c.customerNumber) AS clientes_asociados
FROM offices o
JOIN employees e ON o.officeCode = e.officeCode
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
GROUP BY o.officeCode, o.city;

-- Día de mayores ventas de automóviles: descubra qué día de la semana se registra el mayor número de ventas de automóviles.
SELECT DAYNAME(o.orderDate) AS dia_semana, COUNT(*) AS ventas
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN products p ON od.productCode = p.productCode
WHERE p.productLine LIKE '%Cars%'
GROUP BY dia_semana
LIMIT 1;

-- Corrección de datos territoriales faltantes: Hay algunos valores faltantes (NA) en la variable " territory " de la tabla " offices ". Podemos usar una instrucción "case when" para corregir estos valores y establecerlos en " USA".
UPDATE offices
SET territory = 'USA'
WHERE territory IS NULL OR territory = 'NA';

-- Estadísticas de empleados de la familia Patterson: calcule el monto promedio del carrito y el total de artículos, año por mes, para las compras realizadas en los años 2004 y 2005 por clientes asistidos por empleados de la familia Patterson
SELECT YEAR(o.orderDate) AS anio, MONTH(o.orderDate) AS mes,
       AVG(od.quantityOrdered * od.priceEach) AS promedio_carrito,
       SUM(od.quantityOrdered) AS total_items
FROM employees e
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
JOIN orders o ON c.customerNumber = o.customerNumber
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE (e.lastName = 'Patterson')
  AND YEAR(o.orderDate) IN (2004, 2005)
GROUP BY anio, mes;

-- Ejercicio 3 (Usar subconsultas)
-- Análisis de compras anuales: Analicemos algunos cálculos avanzados mediante subconsultas. Queremos encontrar el importe promedio del carrito y el total de artículos, desglosados por año y mes. Esto se aplica específicamente a las compras realizadas en los años 2004 y 2005, pero nos interesan los clientes atendidos por empleados de la familia Patterson.
SELECT anio, mes,
       AVG(total_carrito) AS promedio_carrito,
       AVG(total_items) AS promedio_items
FROM (
    SELECT YEAR(o.orderDate) AS anio, MONTH(o.orderDate) AS mes,
           (od.quantityOrdered * od.priceEach) AS total_carrito,
           od.quantityOrdered AS total_items
    FROM employees e
    JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
    JOIN orders o ON c.customerNumber = o.customerNumber
    JOIN orderdetails od ON o.orderNumber = od.orderNumber
    WHERE e.lastName = 'Patterson'
      AND YEAR(o.orderDate) IN (2004, 2005)
) AS sub
GROUP BY anio, mes;

-- Viaje a la oficina: ¡Llegó una misión especial! Visitaremos algunas de nuestras oficinas personalmente. Queremos identificar cuáles tienen empleados que atienden a clientes con información estatal vacía. Visitaremos estas oficinas para charlar y asegurarnos de que todo esté en orden.
SELECT DISTINCT o.officeCode, o.city, o.country
FROM offices o
JOIN employees e ON o.officeCode = e.officeCode
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
WHERE c.state IS NULL;


 