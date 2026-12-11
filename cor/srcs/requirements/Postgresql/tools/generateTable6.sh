#!/bin/bash

echo "generateTable 6"

repertoire="/tmp/csv/item"

# [] -d test l'existence d'un repertoire
if [ -d "$repertoire" ]
then
	echo "repertoir csv item found"

    psql -d piscineds -c "DROP TABLE IF EXISTS items;"

    psql -d piscineds -c "CREATE TABLE items (
    product_id INTEGER,
    category_id BIGINT,
    category_code VARCHAR(50),
    brand VARCHAR(50)
    );"

    psql -d piscineds -c "\copy items FROM '/tmp/csv/item/item.csv' DELIMITER ',' CSV HEADER;"
    psql -d piscineds -c "GRANT ALL PRIVILEGES ON TABLE \"items\" TO \"gschwart\";"

    echo "items table create"

    tableName="items"

    psql -d piscineds -c "
    SELECT *
    FROM customers
    LEFT JOIN items
    USING (product_id);
    "
else
	echo "repertoir csv item not found: erreur"
fi
