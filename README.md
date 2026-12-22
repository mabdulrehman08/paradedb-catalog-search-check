# ParadeDB catalog search regression check

This fixture checks a small retail search contract against ParadeDB's open-source pg_search extension. An exact phrase query should return the available trail shoe, skip the unavailable listing, and ignore partial matches. Once the remaining shoe goes out of stock, the same query should return zero rows within the transaction.

## Run

Requires Docker and ParadeDB 0.27.0. The container does not publish a host port.

```sh
docker run --rm -d --name paradedb-catalog-check -e POSTGRES_PASSWORD=local-demo paradedb/paradedb:0.27.0
docker exec paradedb-catalog-check pg_isready -h 127.0.0.1 -U postgres
```

Repeat the readiness command until it reports accepting connections, then run the fixture:

```sh
docker exec -i paradedb-catalog-check psql -U postgres -v ON_ERROR_STOP=1 < catalog.sql
docker stop paradedb-catalog-check
```

In PowerShell, use this for the fixture command:

```powershell
Get-Content -Raw catalog.sql | docker exec -i paradedb-catalog-check psql -U postgres -v ON_ERROR_STOP=1
```

The initial result is item 2, **Trail running shoe**. Both assertions must pass before the transaction rolls back. A regression raises an error and exits nonzero. The four listings are synthetic. The check covers result correctness and read-your-writes within one transaction.

[ParadeDB and pg_search source](https://github.com/paradedb/paradedb)
