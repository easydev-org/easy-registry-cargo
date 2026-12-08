// Command registry runs a registry that contains ONLY the cargo plugin, using
// the shared core/server bootstrap. Each plugin repo ships its own single-
// protocol registry binary this way.
package main

import (
	"flag"
	"log"
	"os"
	"time"

	_ "github.com/easydev-org/easy-registry-cargo" // registers "cargo"
	"github.com/easydev-org/easy-registry/core/server"
)

func main() {
	listen := flag.String("listen", ":8080", "HTTP listen address")
	data := flag.String("data", "./data", "substrate root")
	selfBase := flag.String("self-base", "", "external base URL")
	proxy := flag.String("upstream-proxy", os.Getenv("HTTPS_PROXY"), "HTTP proxy for upstream fetches")
	flag.Parse()
	if err := server.Serve(server.Options{
		Listen: *listen, DataDir: *data, Protocols: []string{"cargo"},
		SelfBase: *selfBase, UpstreamProxy: *proxy, GCInterval: time.Hour, GCGrace: time.Hour,
	}); err != nil {
		log.Fatal(err)
	}
}
