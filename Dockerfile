FROM golang:1.27.3 AS build
WORKDIR /src
COPY go.mod ./
COPY main.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -o /app main.go

FROM scratch
COPY --from=build /app /app
EXPOSE 4444
ENTRYPOINT ["/app"]
