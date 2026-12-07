#!/bin/bash

echo "generateTable 6"

repertoire="/tmp/csv/item"

# [] -d test l'existence d'un repertoire
if [ -d "$repertoire" ]
then
	echo "repertoir csv item found"

    psql -d piscineds -c "DROP TABLE IF EXISTS items;"

    psql -d piscineds -c "CREATE TABLE items (
    event_time TIMESTAMPTZ,
    event_type VARCHAR(50),
    product_id INTEGER,
    price NUMERIC(10,2),
    user_id BIGINT,
    user_session UUID
    );"

    psql -d piscineds -c "\copy items FROM 'item.csv' DELIMITER ',' CSV HEADER;"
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
