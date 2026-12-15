#!/usr/bin/env bash

set -ex -o pipefail

if [[ "${target_platform}" == linux-* ]]; then
  export CFLAGS=${CFLAGS//-O2/}
  export CPPFLAGS=${CPPFLAGS//-O2/}
  export CXXFLAGS=${CXXFLAGS//-O2/}
elif [[ "${target_platform}" == osx-* ]]; then
  export ac_cv_sys_symbol_underscore=yes
fi

if [[ "${target_platform}" == "win-64" ]]; then
  # build.bat only ran the .bat activation scripts, which set few variables;
  # source the bash ones of the m2w64 toolchain to get CFLAGS, LDFLAGS, ...
  set +ex
  for f in "${BUILD_PREFIX}"/etc/conda/activate.d/*.sh; do source "$f"; done
  set -ex
  # windres receives CPPFLAGS and does not understand -O2 (--output-format)
  # or -isystem (-i is --input).
  CPPFLAGS="${CPPFLAGS//-O2/}"
  export CPPFLAGS="${CPPFLAGS//-isystem /-I}"
  # Build a MinGW-w64 DLL into %LIBRARY_PREFIX% (same approach as gmp-feedstock).
  export PREFIX=${PREFIX}/Library
  ./configure --prefix=$PREFIX \
    --host=$CONDA_TOOLCHAIN_HOST \
    --enable-shared \
    --disable-static \
    --with-libgpg-error-prefix=$PREFIX \
    || (cat config.log; exit 1)
else
  ./autogen.sh
  ./configure --prefix=$PREFIX
fi

make -j$CPU_COUNT
make install

if [[ "${target_platform}" == "win-64" ]]; then
  # Generate an MSVC import library for the MinGW DLL.
  gendef $PREFIX/bin/libgcrypt-20.dll
  $CONDA_TOOLCHAIN_HOST-dlltool -d libgcrypt-20.def -D libgcrypt-20.dll -l $PREFIX/lib/gcrypt.lib
fi
