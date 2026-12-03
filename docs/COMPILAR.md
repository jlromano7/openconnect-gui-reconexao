# Como compilar (Windows, MSYS2 UCRT64)

O programa é compilado no ambiente **UCRT64** do [MSYS2](https://www.msys2.org/), usando o
Qt 6 e o GnuTLS do próprio MSYS2 e um libopenconnect 9.12 compilado a partir do código-fonte.

## 1. Instalar o MSYS2 e os pacotes

Instale o MSYS2, abra o terminal **MSYS2 UCRT64** e rode:

```sh
pacman -Syuu   # repita até não haver mais atualizações
pacman -S --needed git base-devel autotools zip \
    mingw-w64-ucrt-x86_64-{gcc,cmake,ninja,pkgconf,qt6-base,qt6-scxml,spdlog} \
    mingw-w64-ucrt-x86_64-{gnutls,libxml2,lz4,p11-kit,stoken,zlib,nettle,gmp,libidn2}
```

## 2. Compilar o libopenconnect

```sh
contrib/build_openconnect_ucrt64.sh
```

O script baixa o openconnect `v9.12`, aplica `contrib/patches/openconnect-9.12-mingw-compat.patch`
(o MinGW atual não tem mais o cabeçalho `sec_api/stdlib_s.h`), compila sem traduções e instala
em `/ucrt64`.

## 3. Compilar o programa e montar a release

```sh
FORK_GITHUB_REPO=dono/nome-do-repositorio contrib/deploy_ucrt64.sh
```

O resultado fica em `release/` (pasta pronta para uso) e em `OpenConnect-GUI-<versão>-win64.zip`.
`FORK_GITHUB_REPO` diz onde o programa procura versões novas; sem ele, a verificação de
atualização fica desligada.

## Opções do CMake acrescentadas

| Opção | Efeito |
|---|---|
| `OC_USE_SYSTEM_DEPS=ON` | Usa o openconnect e o GnuTLS instalados no MSYS2, em vez dos zips pré-montados em `external/` que o projeto original espera. |
| `FORK_GITHUB_REPO=dono/nome` | Endereço do repositório no GitHub para verificar e baixar versões novas. |

## Onde está a reconexão

Em `src/dialog/mainwindow.cpp` e `mainwindow.h`: `scheduleReconnect()`, `probeAndReconnect()`,
`startConnection()` e o tratamento de `STATUS_DISCONNECTED` em `changeStatus()`.
