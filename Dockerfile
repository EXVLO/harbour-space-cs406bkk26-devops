FROM golang:1.27.3
WORKDIR /app
COPY go.mod ./
COPY main.go ./
RUN go build -o app main.go
EXPOSE 4444
CMD ["./app"]
