#NOTE: Build me using the root of the repo as context
FROM haskell:9.10.3-slim-bookworm AS builder

RUN apt-get update && \
	apt install --no-install-recommends -y \
	liblzma-dev \ 
	pkg-config \
	yq

WORKDIR /app
RUN mkdir -p /app/images /app/common /out
COPY ./images/package.yaml /app/images/
COPY ./common/package.yaml /app/common/
COPY stack.yaml stack.yaml.lock /app/
RUN yq -y -i '.packages=["images","common"]' stack.yaml 
RUN stack build --only-dependencies

COPY ./images/ /app/images
COPY ./common/ /app/common
RUN stack build conflix-images --ghc-options=-O2 \
	--copy-bins --local-bin-path "/out"

FROM debian:bookworm-slim AS runner
RUN apt-get update && \
	apt install --no-install-recommends -y curl

RUN mkdir -p /app
COPY --from=builder --chmod=0755 /out/images /app/images

ARG VERSION
ENV VERSION=$VERSION

USER nobody
WORKDIR /app
EXPOSE 80
ENV PORT=80
ENTRYPOINT ["./images"] 
