# easy-registry-cargo

The **cargo** protocol plugin for [easy-registry](https://github.com/easydev-org/easy-registry),
as an independent repository. Depends only on `github.com/easydev-org/easy-registry/core`.

```sh
go build ./...
go test ./...
```

Compose it into a server with a blank import: `import _ "github.com/easydev-org/easy-registry-cargo"`.
