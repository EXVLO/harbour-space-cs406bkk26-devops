FROM golang:1.27.3 AS build
WORKDIR /src
COPY go.mod ./
COPY main.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -o /app main.go

# Small static health-check binary; scratch has no curl/wget.
RUN cat > /tmp/healthcheck.go <<'EOF'
package main

import (
	"net/http"
	"os"
	"time"
)

func main() {
	client := http.Client{Timeout: 2 * time.Second}
	response, err := client.Get("http://127.0.0.1:4444/")
	if err != nil {
		os.Exit(1)
	}
	defer response.Body.Close()

	if response.StatusCode != http.StatusOK {
		os.Exit(1)
	}
}
EOF
RUN CGO_ENABLED=0 GOOS=linux go build -o /healthcheck /tmp/healthcheck.go

FROM scratch
COPY --from=build /app /app
COPY --from=build /healthcheck /healthcheck
EXPOSE 4444
HEALTHCHECK --interval=10s --timeout=2s CMD ["/healthcheck"]
ENTRYPOINT ["/app"]
