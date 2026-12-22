#NOTE: Build me using the root of the repo as context
FROM haskell:9.10.3-slim-bookworm AS builder

RUN apt-get update && \
	apt install --no-install-recommends -y \
	wget \
	pkg-config \
	libpcre3-dev \
    liblzma-dev \
	yq

WORKDIR /app
RUN mkdir -p /app/scanner /app/common /out
COPY ./scanner/package.yaml /app/scanner/
COPY ./common/package.yaml /app/common/
COPY ./api-client/package.yaml /app/api-client/
COPY stack.yaml stack.yaml.lock /app/
RUN yq -y -i '.packages=["scanner","common","api-client"]' stack.yaml 
RUN stack build --only-dependencies

COPY ./scanner/ /app/scanner
COPY ./common/ /app/common
COPY ./api-client/ /app/api-client
RUN stack build conflix-scanner --ghc-options=-O2 \
	--copy-bins --local-bin-path "/out"


FROM debian:bookworm-slim AS base-runner
FROM base-runner AS ffmpeg
RUN mkdir /out/
RUN apt-get update && \
	apt install --no-install-recommends -y wget \
		ca-certificates xz-utils
# TODO: Bump debian to be able to get ffmpeg v7 ootb
RUN export ARCH=`dpkg --print-architecture`; \
	wget https://johnvansickle.com/ffmpeg/releases/ffmpeg-release-$ARCH-static.tar.xz && \
	tar -xf ffmpeg-release-$ARCH-static.tar.xz && \
	cp ffmpeg-*-$ARCH-static/ff* /out/ && \
	chmod +x /out/ffmpeg /out/ffprobe


FROM base-runner AS runner
RUN apt-get update && \
	apt install --no-install-recommends -y curl libpcre3-dev

RUN mkdir -p /app
COPY --from=ffmpeg --chmod=0755 /out/ffmpeg /out/ffprobe /usr/local/bin/
COPY --from=builder --chmod=0755 /out/scanner /app/scanner

ARG VERSION
ENV VERSION=$VERSION

USER nobody
WORKDIR /app
EXPOSE 80
ENV PORT=80
ENTRYPOINT ["./scanner"] 
