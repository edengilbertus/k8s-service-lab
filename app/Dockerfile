FROM golang:1.27-alpine AS build
WORKDIR /src
COPY go.mod ./
COPY *.go ./
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /greeter-api .

FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /greeter-api /greeter-api
ENTRYPOINT ["/greeter-api"]
