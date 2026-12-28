# hikari-macports

A MacPorts ports tree for Hikari OS's ports.

## Layout

Ports go in `<category>/<portname>/Portfile`, the same as the main MacPorts
tree. Patches and other support files go in `<category>/<portname>/files/`.

```
devel/
  example/
    Portfile
    files/
      patch-fix-build.diff
```

## Using this tree

To work on one port, run `port` in its directory: MacPorts uses the Portfile
there, and this tree's PortGroups, without the tree being configured.

```sh
cd devel/hkrt-foundation
port lint --nitpick
sudo port test
```

To install ports by name, or for ports that depend on each other:

1. Clone this repository and add it to `/opt/local/etc/macports/sources.conf`, **above** the default
   rsync line, so ports here take precedence over the same names upstream:

   ```
   file:///path/to/hikari-macports
   rsync://rsync.macports.org/macports/release/tarballs/ports.tar.gz [default]
   ```

2. Build the index. Run it again whenever you add, rename or change the
   version of a port:

   ```sh
   portindex
   ```

3. The ports are now visible to `port`:

   ```sh
   port info <portname>
   sudo port install <portname>
   ```

`PortIndex` is generated, so it is not checked in.

## Adding a port

Start from this skeleton in `<category>/<portname>/Portfile`:

```tcl
# -*- coding: utf-8; mode: tcl; tab-width: 4; indent-tabs-mode: nil; c-basic-offset: 4 -*- vim:fenc=utf-8:ft=tcl:et:sw=4:ts=4:sts=4

PortSystem          1.0

name                example
version             1.0.0
revision            0
categories          devel
license             MIT
maintainers         nomaintainer
description         One-line description
long_description    {*}${description}
homepage            https://example.com

master_sites        https://example.com/downloads/
checksums           rmd160  0 \
                    sha256  0 \
                    size    0
```

For an xmake project, add `PortGroup xmake 1.0` under `PortSystem`. It runs
`xmake f` / `xmake build` / `xmake install` with MacPorts' compiler, flags,
arch and deployment target. Options and usage are documented at the top of
`_resources/port1.0/group/xmake-1.0.tcl`. MacPorts looks for PortGroups in this
tree's `_resources` first, then falls back to the main tree's.

Then check it and fill in the real checksums:

```sh
port lint --nitpick <portname>
sudo port -v checksum <portname>   # prints the correct values on mismatch
```
