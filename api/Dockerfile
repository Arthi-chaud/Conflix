#NOTE: Build me using the root of the repo as context
FROM haskell:9.10.3-slim-bookworm AS builder

RUN apt-get update && \
	apt install --no-install-recommends -y \
	liblzma-dev \
	libwebp-dev \
	pkg-config \
	postgresql-client \
	libpq-dev \
	yq

WORKDIR /app
RUN mkdir -p /app/api /app/common /out
COPY ./api/package.yaml /app/api/
COPY ./common/package.yaml /app/common/
COPY stack.yaml stack.yaml.lock /app/
RUN yq -y -i '.packages=["api","common"]' stack.yaml 
RUN stack build --only-dependencies

COPY ./api/ /app/api
COPY ./common/ /app/common
RUN stack build conflix-api --ghc-options=-O2 \
	--copy-bins --local-bin-path "/out"

FROM debian:bookworm-slim AS runner
RUN apt-get update && \
	apt install --no-install-recommends -y \
	libwebp-dev \
	libpq-dev \ 
	curl \
	ca-certificates

RUN mkdir -p /app
COPY --from=builder --chmod=0755 /out/api /app/api
COPY ./api/migrations /app/migrations

ARG VERSION
ENV VERSION=$VERSION

USER nobody
WORKDIR /app
EXPOSE 80
ENV PORT=80
ENTRYPOINT ["./api"] 
