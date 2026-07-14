# syntax=docker/dockerfile:1

# ---- build stage -----------------------------------------------------------
FROM golang:1.22-alpine AS build

WORKDIR /src

COPY go.mod ./

COPY . .

RUN go mod tidy \
    && CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/max-weather-app .


FROM alpine:3.20

RUN apk add --no-cache ca-certificates \
    && addgroup -g 1000 -S app && adduser -u 1000 -S -G app app

COPY --from=build /out/max-weather-app /max-weather-app

USER 1000:1000

EXPOSE 8080

ENTRYPOINT ["/max-weather-app"]
