#!/bin/bash
# LFSHS Toolchain Builder
# Creates optimized GCC/Binutils/Glibc for AI workloads

set -e

# Versions
GCC_VERSION="14.1.0"
BINUTILS_VERSION="2.42"
GLIBC_VERSION="2.40"
GMP_VERSION="6.3.0"
MPFR_VERSION="4.2.1"
MPC_VERSION="1.3.1"

# Optimization flags
export CFLAGS="-O3 -march=native -mtune=native -pipe -flto -fuse-linker-plugin"
export CXXFLAGS="${CFLAGS}"
export LDFLAGS="-Wl,-O3 -Wl,--as-needed -flto"
export MAKEFLAGS="-j$(nproc)"

# Directories
LFS=/mnt/lfs
LFS_TGT=$(uname -m)-lfs-linux-gnu
SOURCES_DIR=$(pwd)/sources
BUILD_DIR=$(pwd)/build

mkdir -p ${SOURCES_DIR} ${BUILD_DIR}

echo "=========================================="
echo "LFSHS Toolchain Build System"
echo "Target: ${LFS_TGT}"
echo "Optimization: Native CPU"
echo "=========================================="

# Download sources
download_sources() {
    cd ${SOURCES_DIR}
    
    echo "Downloading toolchain sources..."
    
    # GCC
    wget -c https://ftp.gnu.org/gnu/gcc/gcc-${GCC_VERSION}/gcc-${GCC_VERSION}.tar.xz
    
    # Binutils
    wget -c https://ftp.gnu.org/gnu/binutils/binutils-${BINUTILS_VERSION}.tar.xz
    
    # Glibc
    wget -c https://ftp.gnu.org/gnu/glibc/glibc-${GLIBC_VERSION}.tar.xz
    
    # GCC prerequisites
    wget -c https://ftp.gnu.org/gnu/gmp/gmp-${GMP_VERSION}.tar.xz
    wget -c https://ftp.gnu.org/gnu/mpfr/mpfr-${MPFR_VERSION}.tar.xz
    wget -c https://ftp.gnu.org/gnu/mpc/mpc-${MPC_VERSION}.tar.gz
    
    echo "All sources downloaded."
}

# Build Binutils Pass 1
build_binutils() {
    echo "Building Binutils ${BINUTILS_VERSION}..."
    
    cd ${BUILD_DIR}
    tar -xf ${SOURCES_DIR}/binutils-${BINUTILS_VERSION}.tar.xz
    cd binutils-${BINUTILS_VERSION}
    mkdir -v build && cd build
    
    ../configure \
        --prefix=${LFS}/tools \
        --with-sysroot=${LFS} \
        --target=${LFS_TGT} \
        --disable-nls \
        --enable-gprofng=no \
        --disable-werror \
        --enable-default-hash-style=gnu \
        --enable-64-bit-bfd \
        --enable-lto \
        --enable-plugins
    
    make ${MAKEFLAGS}
    make install
    
    echo "Binutils installed."
}

# Build GCC Pass 1
build_gcc() {
    echo "Building GCC ${GCC_VERSION}..."
    
    cd ${BUILD_DIR}
    tar -xf ${SOURCES_DIR}/gcc-${GCC_VERSION}.tar.xz
    cd gcc-${GCC_VERSION}
    
    # Extract GCC prerequisites
    tar -xf ${SOURCES_DIR}/gmp-${GMP_VERSION}.tar.xz
    mv -v gmp-${GMP_VERSION} gmp
    tar -xf ${SOURCES_DIR}/mpfr-${MPFR_VERSION}.tar.xz
    mv -v mpfr-${MPFR_VERSION} mpfr
    tar -xf ${SOURCES_DIR}/mpc-${MPC_VERSION}.tar.gz
    mv -v mpc-${MPC_VERSION} mpc
    
    # Configure for native optimizations
    mkdir -v build && cd build
    
    ../configure \
        --target=${LFS_TGT} \
        --prefix=${LFS}/tools \
        --with-glibc-version=2.40 \
        --with-sysroot=${LFS} \
        --with-newlib \
        --without-headers \
        --enable-default-pie \
        --enable-default-ssp \
        --disable-nls \
        --disable-shared \
        --disable-multilib \
        --disable-libatomic \
        --disable-libgomp \
        --disable-libquadmath \
        --disable-libssp \
        --disable-libvtv \
        --enable-languages=c,c++ \
        --enable-lto \
        --with-arch=native \
        --with-tune=native
    
    make ${MAKEFLAGS}
    make install
    
    # Create compatibility symlinks
    cd ${LFS}/tools
    cat gcc/limitx.h gcc/glimits.h gcc/limity.h > \
        $(dirname $(${LFS_TGT}-gcc -print-libgcc-file-name))/include/limits.h
    
    echo "GCC Pass 1 installed."
}

# Build Glibc
build_glibc() {
    echo "Building Glibc ${GLIBC_VERSION}..."
    
    cd ${BUILD_DIR}
    tar -xf ${SOURCES_DIR}/glibc-${GLIBC_VERSION}.tar.xz
    cd glibc-${GLIBC_VERSION}
    mkdir -v build && cd build
    
    echo "rootsbindir=/usr/sbin" > configparms
    
    ../configure \
        --prefix=/usr \
        --host=${LFS_TGT} \
        --build=$(../scripts/config.guess) \
        --enable-kernel=5.15 \
        --with-headers=${LFS}/usr/include \
        --disable-nscd \
        --enable-stack-protector=strong \
        --enable-cet \
        --disable-werror \
        libc_cv_slibdir=/usr/lib
    
    make ${MAKEFLAGS}
    make DESTDIR=${LFS} install
    
    # Fix LSB compliance
    sed '/RTLDLIST=/s@/usr@@g' -i ${LFS}/usr/bin/ldd
    
    echo "Glibc installed."
}

# Main build sequence
main() {
    echo "Starting LFSHS toolchain build..."
    
    # Ensure proper environment
    if [ -z "${LFS}" ]; then
        echo "Error: LFS not set!"
        exit 1
    fi
    
    download_sources
    build_binutils
    build_gcc
    build_glibc
    
    echo ""
    echo "=========================================="
    echo "Toolchain build complete!"
    echo "Tools installed to: ${LFS}/tools"
    echo "=========================================="
}

# Execute
main
