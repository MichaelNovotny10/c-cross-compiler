set -e

sudo apt install -y build-essential bison flex libgmp3-dev libmpc-dev libmpfr-dev texinfo libisl-dev

export PREFIX="$HOME/opt/cross"
export TARGET=i686-elf
export PATH="$PREFIX/bin:$PATH"

curl -fLO https://ftp.gnu.org/gnu/binutils/binutils-2.47.tar.gz
curl -fLO https://ftp.gnu.org/gnu/gcc/gcc-16.2.0/gcc-16.2.0.tar.gz
curl -fLO https://ftp.gnu.org/gnu/gdb/gdb-18.1.tar.gz

tar -xzf binutils-2.47.tar.gz
tar -xzf gcc-16.2.0.tar.gz
tar -xzf gdb-18.1.tar.gz

mkdir build-binutils && cd build-binutils
../binutils-2.47/configure --target=$TARGET --prefix="$PREFIX" --with-sysroot --disable-nls --disable-werror --enable-default-execstack=no
make -j$(nproc)
make install
cd ..

mkdir build-gdb && cd build-gdb
../gdb-18.1/configure --target=$TARGET --prefix="$PREFIX" --disable-werror
make -j$(nproc) all-gdb
make install-gdb
cd ..

mkdir build-gcc && cd build-gcc
../gcc-16.2.0/configure --target=$TARGET --prefix="$PREFIX" --disable-nls --enable-languages=c,c++ --without-headers --enable-initfini-array --disable-hosted-libstdcxx
make -j$(nproc) all-gcc
make -j$(nproc) all-target-libgcc
make -j$(nproc) all-target-libstdc++-v3
make install-gcc
make install-target-libgcc
make install-target-libstdc++-v3
cd ..

echo 'export PATH="$HOME/opt/cross/bin:$PATH"' >> ~/.bashrc
