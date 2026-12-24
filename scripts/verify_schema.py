"""Read-only deployed schema check; uses protected Jenkins environment variables."""
import os
from urllib.parse import parse_qs, urlsplit


def parse_jdbc(jdbc):
    if not jdbc.startswith("jdbc:postgresql://"):
        raise ValueError("Expected a PostgreSQL JDBC URL")
    url = urlsplit(jdbc[5:])
    options = parse_qs(url.query)
    if (not url.hostname or not url.path.strip("/") or url.username is not None
            or url.password is not None or options.get("sslmode") != ["verify-full"]
            or set(options) != {"sslmode"} or url.fragment
            or "/" in url.path.strip("/") or "," in url.hostname):
        raise ValueError("Use a single hostname, database and sslmode=verify-full; no credentials in URL")
    return dict(host=url.hostname, port=url.port or 5432,
                dbname=url.path.lstrip("/"), sslmode="verify-full")


def main():
    import psycopg
    try:
        settings = parse_jdbc(os.environ["LIQUIBASE_COMMAND_URL"])
        settings["user"] = os.environ["LIQUIBASE_COMMAND_USERNAME"]
        settings["password"] = os.environ["LIQUIBASE_COMMAND_PASSWORD"]
        settings["sslrootcert"] = os.environ["PGSSLROOTCERT"]
        with psycopg.connect(**settings, connect_timeout=5,
                             options="-c statement_timeout=5000 -c default_transaction_read_only=on") as conn:
            with conn.cursor() as cur:
                cur.execute("""SELECT EXISTS (
                    SELECT 1 FROM information_schema.columns
                    WHERE table_schema='cicd_demo' AND table_name='orders'
                    AND column_name='status' AND is_nullable='NO'
                ), EXISTS (
                    SELECT 1 FROM pg_index
                    WHERE indexrelid=to_regclass('cicd_demo.orders_customer_created_idx')
                    AND indisvalid
                )""")
                if cur.fetchone() != (True, True):
                    raise RuntimeError("Expected schema or index is absent")
        print("Read-only schema verification passed")
    except (KeyError, ValueError, RuntimeError, psycopg.Error) as exc:
        # Do not disclose connection metadata or credentials in logs.
        print(f"Schema verification failed ({type(exc).__name__})")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
