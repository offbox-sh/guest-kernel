FROM ubuntu:24.04@sha256:541f4bc68ba6724c7bbf055e3f8e9fd1be134f690a5521a22e7904249ed82f09 AS tools
ARG APT_SNAPSHOT
# The snapshot archive is HTTPS only, so the certificates come first.
RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends ca-certificates \
 && apt-get update -qq --snapshot "$APT_SNAPSHOT" \
 && apt-get install -y -qq --no-install-recommends --snapshot "$APT_SNAPSHOT" \
      bc bison flex gcc git libc6-dev libelf-dev libssl-dev make perl python3 xz-utils \
      gcc-x86-64-linux-gnu gcc-aarch64-linux-gnu

FROM tools AS source
ARG LINUX_COMMIT
ARG FIRECRACKER_COMMIT
COPY fetch.sh /build/
RUN /build/fetch.sh https://github.com/amazonlinux/linux "$LINUX_COMMIT" /linux \
 && /build/fetch.sh https://github.com/firecracker-microvm/firecracker "$FIRECRACKER_COMMIT" /firecracker

FROM source AS compile
ARG MACHINE
ARG LOCALVERSION
ARG SOURCE_DATE_EPOCH
COPY offbox.config configure.sh compile.sh /build/
RUN /build/configure.sh "$MACHINE" "$LOCALVERSION"
RUN /build/compile.sh "$MACHINE" /out

FROM source AS archive
RUN mkdir /out \
 && git -C /linux archive --prefix=linux/ HEAD | xz -T0 > /out/linux-source.tar.xz

FROM scratch AS kernel
COPY --from=compile /out/ /

FROM scratch AS linux-source
COPY --from=archive /out/ /
