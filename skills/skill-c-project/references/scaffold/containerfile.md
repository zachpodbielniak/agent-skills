#### `Containerfile`

```dockerfile
# Stage 1: Builder
FROM registry.fedoraproject.org/fedora-minimal:43 AS builder

RUN microdnf install -y \
    gcc make pkgconf-pkg-config \
    glib2-devel \
    && microdnf clean all

WORKDIR /build
COPY . .

RUN make -j$(nproc) all && \
    make install DESTDIR=/install PREFIX=/usr

# Stage 2: Runtime
FROM registry.fedoraproject.org/fedora-minimal:43

RUN microdnf install -y \
    glib2 \
    && microdnf clean all

COPY --from=builder /install /

# Refresh shared library cache
RUN ldconfig

ENTRYPOINT ["{project}"]
```

Extend the `microdnf install` lines to include all runtime dependencies.
