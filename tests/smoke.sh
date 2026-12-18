#!/bin/sh
set -eu

python3 -B -c "import ast, pathlib; ast.parse(pathlib.Path('debians-build').read_text(encoding='utf-8'))"
python3 -B -c "import tomllib; tomllib.load(open('recipes/python-gpiodev.toml', 'rb'))"
python3 debians-build --help >/dev/null
make -n image >/dev/null
make -n example >/dev/null
make -n example-arm64 >/dev/null
