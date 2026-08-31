import sqlite3, csv

conn = sqlite3.connect('nepal_flood_climate.db')
cur = conn.cursor()

cur.executescript(open('sql/01_schema.sql').read())

with open('data/climate_filtered.csv', newline='', encoding='utf-8') as f:
    r = csv.DictReader(f)
    cols = r.fieldnames
    rows = [tuple(row[c] if row[c] != '' else None for c in cols) for row in r]
cur.executemany(
    f"INSERT INTO stg_climate_raw ({','.join(cols)}) VALUES ({','.join('?' for _ in cols)})",
    rows
)

with open('data/nepal_disaster_events.csv', newline='', encoding='utf-8') as f:
    r = csv.DictReader(f)
    cols = r.fieldnames
    rows = [tuple(row[c] if row[c] != '' else None for c in cols) for row in r]
cur.executemany(
    f"INSERT INTO stg_disasters_raw ({','.join(cols)}) VALUES ({','.join('?' for _ in cols)})",
    rows
)

cur.executescript(open('sql/03_transform.sql').read())
cur.executescript(open('sql/07_reporting_views.sql').read())

conn.commit()
print('dim_country:', cur.execute('SELECT COUNT(*) FROM dim_country').fetchone()[0])
print('fact_climate:', cur.execute('SELECT COUNT(*) FROM fact_climate').fetchone()[0])
print('fact_disaster_events:', cur.execute('SELECT COUNT(*) FROM fact_disaster_events').fetchone()[0])
conn.close()
