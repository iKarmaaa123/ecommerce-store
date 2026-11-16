FROM golang:1.27-alpine as build

WORKDIR /wd

COPY . .

RUN go mod download

RUN go build -o app main.go

FROM golang:1.27-alpine

WORKDIR /app

COPY --from=build /wd /app

EXPOSE 8086

CMD ["./app"]