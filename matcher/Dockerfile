#NOTE: Build me using the root of the repo as context
FROM haskell:9.10.3-slim-bookworm AS builder

RUN apt-get update && \
	apt install --no-install-recommends -y \
	pkg-config \
	yq

WORKDIR /app
RUN mkdir -p /app/matcher /app/common /out
COPY ./matcher/package.yaml /app/matcher/
COPY ./common/package.yaml /app/common/
COPY ./api-client/package.yaml /app/api-client/
COPY stack.yaml stack.yaml.lock /app/
RUN yq -y -i '.packages=["matcher","common","api-client"]' stack.yaml 
RUN stack build --only-dependencies

COPY ./matcher/ /app/matcher
COPY ./common/ /app/common
COPY ./api-client/ /app/api-client
RUN stack build conflix-matcher --ghc-options=-O2 \
	--copy-bins --local-bin-path "/out"

FROM debian:bookworm-slim AS runner
RUN apt-get update && \
	apt install --no-install-recommends -y \
	curl \
	ca-certificates

RUN mkdir -p /app
COPY --from=builder --chmod=0755 /out/matcher /app/matcher

ARG VERSION
ENV VERSION=$VERSION

USER nobody
WORKDIR /app
EXPOSE 80
ENV PORT=80
ENTRYPOINT ["./matcher"] 
