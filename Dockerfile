# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM golang:1.23.3-alpine AS build
WORKDIR /src/server

COPY server/go.mod server/go.sum ./
RUN go mod download

COPY server/main.go server/proc.go ./
ARG TARGETOS=linux
ARG TARGETARCH=amd64
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} go build -trimpath -ldflags="-s -w" -o /out/darkflare-server .

FROM scratch
COPY --from=build /out/darkflare-server /darkflare-server
USER 65532:65532
EXPOSE 8443
ENTRYPOINT ["/darkflare-server"]
CMD ["-o", "https://0.0.0.0:8443", "-c", "/certs/cert.pem", "-k", "/certs/key.pem"]
