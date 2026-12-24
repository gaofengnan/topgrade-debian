topgrade_VERSION=$1
BUILD_VERSION=$2
ARCH=${3:-amd64}  # Default to amd64 if no architecture specified

if [ -z "$topgrade_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <topgrade_version> <build_version> [architecture]"
    echo "Example: $0 18.0.0 1 arm64"
    echo "Example: $0 18.0.0 1 all    # Build for all architectures"
    echo "Supported architectures: amd64, arm64, armhf, all"
    exit 1
fi

# Upstream's own .deb for this architecture (topgrade_<ver>_<arch>.deb)
get_topgrade_release() {
    local arch=$1
    case "$arch" in
        "amd64"|"arm64"|"armhf")
            echo "topgrade_${topgrade_VERSION}_${arch}"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Function to build for a specific architecture
build_architecture() {
    local build_arch=$1
    local topgrade_release

    topgrade_release=$(get_topgrade_release "$build_arch")
    if [ -z "$topgrade_release" ]; then
        echo "❌ Unsupported architecture: $build_arch"
        echo "Supported architectures: amd64, arm64, armhf"
        return 1
    fi

    echo "Building for architecture: $build_arch using $topgrade_release"

    # Clean up any previous builds for this architecture
    rm -rf "$topgrade_release" || true
    rm -f "${topgrade_release}.deb" || true

    # Upstream's .deb, not the tarball: the .deb is built without the
    # self-update feature (the tarballs are built with --all-features and
    # replace their own binary from GitHub), and it carries the man page and
    # shell completions that upstream generates in CI.
    if ! wget "https://github.com/topgrade-rs/topgrade/releases/download/v${topgrade_VERSION}/${topgrade_release}.deb"; then
        echo "❌ Failed to download topgrade .deb for $build_arch"
        return 1
    fi

    # Unpack only the payload; the control data is replaced by ours
    if ! dpkg-deb -x "${topgrade_release}.deb" "$topgrade_release"; then
        echo "❌ Failed to extract topgrade .deb for $build_arch"
        return 1
    fi

    rm -f "${topgrade_release}.deb"

    for f in usr/bin/topgrade usr/share/man/man1/topgrade.1.gz \
             usr/share/bash-completion/completions/topgrade \
             usr/share/zsh/vendor-completions/_topgrade \
             usr/share/fish/vendor_completions.d/topgrade.fish; do
        if [ ! -f "$topgrade_release/$f" ]; then
            echo "❌ Unexpected package layout: $topgrade_release/$f not found"
            return 1
        fi
    done

    # One package for every suite: upstream ships one binary per architecture,
    # so only the old ~<suite> version suffix ever differed. The fixed ~griffo
    # keeps it below the distro's own build of the same version.
    FULL_VERSION="$topgrade_VERSION-${BUILD_VERSION}~griffo_${build_arch}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "topgrade-$build_arch" \
        --build-arg topgrade_VERSION="$topgrade_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$build_arch" \
        --build-arg TOPGRADE_RELEASE="$topgrade_release"; then
        echo "❌ Failed to build Docker image for $build_arch"
        return 1
    fi

    id="$(docker create "topgrade-$build_arch")"
    if ! docker cp "$id:/topgrade_$FULL_VERSION.deb" - > "./topgrade_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package for $build_arch"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./topgrade_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents for $build_arch"
        return 1
    fi

    # Clean up extracted directory
    rm -rf "$topgrade_release" || true

    echo "✅ Successfully built for $build_arch"
    return 0
}

# Main build logic
if [ "$ARCH" = "all" ]; then
    echo "🚀 Building topgrade $topgrade_VERSION-$BUILD_VERSION for all supported architectures..."
    echo ""

    # All supported architectures (the ones upstream publishes a .deb for)
    ARCHITECTURES=("amd64" "arm64" "armhf")

    for build_arch in "${ARCHITECTURES[@]}"; do
        echo "==========================================="
        echo "Building for architecture: $build_arch"
        echo "==========================================="

        if ! build_architecture "$build_arch"; then
            echo "❌ Failed to build for $build_arch"
            exit 1
        fi

        echo ""
    done

    echo "🎉 All architectures built successfully!"
    echo "Generated packages:"
    ls -la topgrade_*.deb
else
    # Build for single architecture
    if ! build_architecture "$ARCH"; then
        exit 1
    fi
fi
