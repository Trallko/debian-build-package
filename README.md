# debians_build

Рабочая среда для быстрой дебианизации произвольных исходников. Проект умеет:

- клонировать или принимать локальный каталог исходников;
- определять распространённые системы сборки: Python/pybuild, CMake, Make, Autotools, Meson;
- генерировать минимальный `debian/` (`control`, `rules`, `changelog`, `copyright`);
- собирать `.deb` локально или в изолированном Docker-контейнере Debian 12;
- хранить повторяемые рецепты в `recipes/*.toml`.

## Быстрый старт

### 1. Собрать Docker-образ

```bash
make image
```

### 2. Собрать пример python-gpiodev

```bash
make example
```

Готовые файлы появятся в `dist/`. Исходники сохраняются в `sources/python-gpiodev`, сгенерированные метаданные Debian — в `sources/python-gpiodev/debian`.

## Работа с локальными исходниками

```bash
python3 debians-build init /path/to/source \
  --name myutility \
  --version 1.0.0 \
  --maintainer "Ivan Ivanov <ivan@example.com>" \
  --description "Short package description"

python3 debians-build docker /path/to/source --output dist
```

Если `dh`, `dpkg-buildpackage` и зависимости уже установлены на хосте, локальная сборка выполняется так:

```bash
python3 debians-build build /path/to/source --output dist
```

## Универсальный запуск без рецепта

Все важные параметры можно передать прямо в команде. Зависимости принимаются флагами `--build-dep` и `--runtime-dep`; каждый флаг можно повторять или передать ему список через запятую.

```bash
python3 debians-build git https://github.com/example/project \
  --ref v1.2.3 \
  --name myutility \
  --version 1.2.3 \
  --maintainer "Ivan Ivanov <ivan@example.com>" \
  --description "One-line description" \
  --profile cmake \
  --build-dep "libfoo-dev,libbar-dev" \
  --runtime-dep "libbar1" \
  --docker \
  --output dist
```

Для исходников без системы сборки используйте `--profile copy` и перечислите пути через `--install-path "build/app -> usr/bin/app"`.

## Сборка под arm64

Для кросс-сборки добавьте `--host-arch arm64`:

```bash
python3 debians-build git https://github.com/example/project \
  --ref v1.2.3 \
  --host-arch arm64 \
  --profile cmake \
  --docker \
  --output dist-arm64
```

Docker-образ содержит `crossbuild-essential-arm64` и arm64-репозитории Debian. Кросс-сборка работает для проектов, чья система сборки поддерживает кросс-компиляцию: CMake, Autotools, Meson, Make. Python-расширения с нативным кодом могут требовать дополнительной настройки upstream-сборки.

Быстрая проверка на минимальном C-проекте:

```bash
make image
make example-arm64
```

## Рецепты

Рецепты описываются в TOML и хранятся отдельно от исходников. Пример — `recipes/python-gpiodev.toml`.

```toml
[package]
name = "myutility"
version = "1.0.0"
maintainer = "Ivan Ivanov <ivan@example.com>"
description = "One-line package description"
homepage = "https://example.com"
copyright = "Year Author Name"
license = "MIT"
profile = "auto"       # auto, python, cmake, make, autotools, meson, copy
architecture = "any"   # any, all, linux-any

[dependencies]
build_depends = ["libfoo-dev"]
depends = ["libfoo1"]

[install]
paths = [
  "build/myutility -> usr/bin",
  "data/* -> usr/share/myutility",
]
docs = ["README.md", "LICENSE"]
```

В `paths` слева указывается путь или glob относительно корня исходников, справа — каталог внутри пакета. Профиль `copy` не вызывает upstream-сборку и полностью полагается на `paths`.

## Клонирование Git-репозитория

```bash
python3 debians-build git https://github.com/example/project \
  --ref v1.2.3 \
  --config recipes/project.toml \
  --docker \
  --output dist
```

Если `--ref` не задан, клонируется ветка по умолчанию. Для ветки или тега используется shallow clone; если это не сработает, выполняется полный clone.

## Очистка

```bash
make clean
```

Команда удаляет `dist/`, `sources/` и `__pycache__/`, возвращая каталог проекта к исходному состоянию. Docker-образ `debians-build:bookworm` при этом сохраняется; для его удаления выполните `docker rmi debians-build:bookworm`.

## Что нужно проверить перед публикацией

Автоматическая генерация создаёт технически корректный каркас, но не заменяет ревью:

- лицензию и авторов в `debian/copyright`;
- зависимости в `debian/control`;
- состав устанавливаемых файлов;
- поведение служб, конфигов и post-install скриптов;
- предупреждения `lintian`.

Для экспериментов и внутренних сборок этого обычно достаточно. Для публикации в Debian требуется полноценная упаковка согласно Debian Policy.
