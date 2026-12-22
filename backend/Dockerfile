FROM golang:1.27.5-trixie AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /server ./cmd/server

FROM alpine:3.23.3
RUN addgroup -S -g 10001 placessenger && adduser -S -D -H -u 10001 -G placessenger placessenger
USER 10001:10001
COPY --from=build /server /server
EXPOSE 8080
ENTRYPOINT ["/server"]
