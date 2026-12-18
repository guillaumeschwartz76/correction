#!/bin/bash

echo "== Enrichissement de la table customers =="

# 1. Creation d'une table items sans doublons
# ON_ERROR_STOP=1 arrete l execution du script a la 1er erreur sql
psql -v ON_ERROR_STOP=1 -d piscineds <<'SQL'

DROP TABLE IF EXISTS items_temps;

-- AS pour creer la table items_temps a partir du resultat de select
-- group by   product_id pour eviter les doublons et reduire le nombre de ligne
CREATE TABLE items_temp AS
SELECT
    product_id,
    MAX(category_id) AS category_id,
    MAX(NULLIF(TRIM(category_code), '')) AS category_code,
    MAX(NULLIF(TRIM(brand), '')) AS brand
FROM items
GROUP BY product_id;

-- Verification : une seule ligne par product_id

SELECT
    COUNT(*) AS total_lignes,
    COUNT(DISTINCT product_id) AS produits_distincts
FROM items_temps;

-- 2. Ajout des colonnes a customers

ALTER TABLE customers
ADD COLUMN IF NOT EXISTS category_id BIGINT,
ADD COLUMN IF NOT EXISTS category_code VARCHAR(255),
ADD COLUMN IF NOT EXISTS brand VARCHAR(255);

-- 3. ajout complement de items a customer

UPDATE customers AS c
SET
    category_id = i.category_id,
    category_code = i.category_code,
    brand = i.brand
FROM items_temps AS i
WHERE c.product_id = i.product_id;

-- 4. Verification du resultat

SELECT
    COUNT(*) AS total_evenements,
    COUNT(category_id) AS evenements_avec_categorie,
    COUNT(category_code) AS evenements_avec_code_categorie,
    COUNT(brand) AS evenements_avec_marque
FROM customers;

SQL

echo "== ajout complement termine =="

