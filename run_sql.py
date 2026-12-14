
from pathlib import Path
import sqlite3

ROOT = Path(__file__).resolve().parent
DB_PATH = ROOT / "database" / "fnb_business_analysis.sqlite"
SQL_PATH = ROOT / "sql" / "00_all_kpi_queries.sql"

if not DB_PATH.exists():
    raise FileNotFoundError(f"Database tidak ditemukan: {DB_PATH}")

if not SQL_PATH.exists():
    raise FileNotFoundError(f"File SQL tidak ditemukan: {SQL_PATH}")

sql_text = SQL_PATH.read_text(encoding="utf-8")

with sqlite3.connect(DB_PATH) as conn:
    cursor = conn.cursor()

    # File ini berisi beberapa query. Eksekusi tiap statement.
    statements = [
        statement.strip()
        for statement in sql_text.split(";")
        if statement.strip()
        and not all(
            line.strip().startswith("--")
            for line in statement.splitlines()
            if line.strip()
        )
    ]

    for index, statement in enumerate(statements, start=1):
        try:
            cursor.execute(statement)
            if cursor.description:
                columns = [col[0] for col in cursor.description]
                rows = cursor.fetchall()

                print(f"\n--- Query {index} ---")
                print(" | ".join(columns))
                for row in rows:
                    print(" | ".join(str(value) for value in row))
        except sqlite3.Error as error:
            print(f"\nQuery {index} gagal: {error}")
