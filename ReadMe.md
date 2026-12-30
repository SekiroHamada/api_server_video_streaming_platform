# Do Migration
in vscode
```bash
goose -dir sql/schema postgres "postgres://postgres:postgres@localhost:5432/streaming?sslmode=disable" up
```

# Generate Go Code for Queries
in vscode
```bash
sqlc generate
go mod tiny
```


