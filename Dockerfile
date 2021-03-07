FROM golang:1.15-alpine as builder

ARG BUILD_ID=0
ARG VERSION=0.0.1

RUN apk update && apk add --no-cache

WORKDIR go/src/test
COPY . .

# Fetch dependencies.
RUN go get -d -v

# Build the binary.
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
      -ldflags='-w -s -extldflags "-static"' -a \
      -o /go/bin/test .

# Create logs dir
RUN mkdir -p logs

# Build app image
# https://github.com/chemidy/smallest-secured-golang-docker-image/blob/master/Dockerfile

FROM scratch

# Copy static executable
COPY --from=builder /go/bin/test /test

# Copy logs dir
COPY --from=builder /go/go/src/test/logs /logs

# Expose stats and metrics
EXPOSE 80

VOLUME ["/logs"]

# Run binary.
ENTRYPOINT ["/test"]
