# -*- coding: utf-8; mode: tcl; c-basic-offset: 4; indent-tabs-mode: nil; tab-width: 4; truncate-lines: t -*- vim:fenc=utf-8:et:sw=4:ts=4:sts=4

# This PortGroup supports the xmake build system (https://xmake.io/).
#
# Usage:
#
#   PortGroup           xmake 1.0
#
# Options:
#
#   xmake.mode          Build mode passed to `xmake f -m`. Default: release
#   xmake.policies      Comma-separated project policies passed to
#                       `xmake f --policies`. Default: package.fetch_only,
#                       so `add_requires()` packages must come from the system
#                       (i.e. MacPorts dependencies) and xmake never downloads
#                       or builds them itself. Set to {} to allow that.
#
# Extra `xmake f` options go in configure.args, extra `xmake build` options in
# build.args, and extra `xmake install` options in destroot.args. build.target
# names the xmake target(s) to build (default: xmake's default targets), e.g.:
#
#   configure.args-append   --with_foo=y
#   build.target            mytool
#
# The compiler (also used as the linker), arch, deployment target and MacPorts' CFLAGS/CXXFLAGS/CPPFLAGS/LDFLAGS are passed
# to xmake explicitly, so compiler selection and the usual flag options work.

options xmake.mode xmake.policies
default xmake.mode          release
default xmake.policies      package.fetch_only

depends_skip_archcheck-append \
                            xmake

# xmake does not take --prefix at configure time; the install dir is given to
# `xmake install -o` in the destroot phase instead.
default configure.cmd       {${prefix}/bin/xmake}
default configure.pre_args  {f -y -c}
default configure.post_args {[xmake::get_configure_args]}
configure.universal_args-delete \
                            --disable-dependency-tracking

# Building for several archs at once is not wired up yet.
universal_variant           no

# MacPorts appends its -jN right after build.cmd, where xmake would read it
# before the task name, so pass the job count in build.post_args instead.
default build.cmd           {${prefix}/bin/xmake}
default build.pre_args      {build}
default build.target        {}
default build.jobs_arg      {}
default build.post_args     {-y -v -j${build.jobs} ${build.target}}

default destroot.cmd        {${prefix}/bin/xmake}
default destroot.pre_args   {install}
default destroot.target     {}
default destroot.destdir    {}
default destroot.post_args  {-y -v -o [shellescape ${destroot}${prefix}]}

# Plain log output, and allow xmake to run if MacPorts is set to build as root.
foreach phase {configure build destroot} {
    ${phase}.env-append     XMAKE_COLORTERM=nocolor \
                            XMAKE_ROOT=y
}
unset phase

namespace eval xmake { }

proc xmake::get_configure_args {} {
    global configure.build_arch macosx_deployment_target \
           configure.cc configure.cxx \
           configure.objc configure.objcxx \
           configure.cflags configure.cxxflags configure.objcflags \
           configure.objcxxflags configure.cppflags configure.ldflags

    set args [list -p macosx -m [option xmake.mode]]
    if {${configure.build_arch} ne {}} {
        lappend args -a ${configure.build_arch}
    }
    if {${macosx_deployment_target} ne {}} {
        lappend args --target_minver=${macosx_deployment_target}
    }

    foreach {flag value} [list \
            --cc  ${configure.cc} \
            --cxx ${configure.cxx} \
            --mm  ${configure.objc} \
            --mxx ${configure.objcxx} \
            --ld  ${configure.cxx} \
            --sh  ${configure.cxx}] {
        if {${value} ne {}} {
            lappend args ${flag}=[shellescape ${value}]
        }
    }

    # xmake has no CPPFLAGS; its --cxflags applies to both C and C++.
    foreach {flag value} [list \
            --cxflags  ${configure.cppflags} \
            --cflags   ${configure.cflags} \
            --cxxflags ${configure.cxxflags} \
            --mflags   [concat ${configure.cppflags} ${configure.objcflags}] \
            --mxxflags [concat ${configure.cppflags} ${configure.objcxxflags}] \
            --ldflags  ${configure.ldflags} \
            --shflags  ${configure.ldflags}] {
        if {[string trim ${value}] ne {}} {
            lappend args ${flag}=[shellescape [join ${value}]]
        }
    }

    if {[option xmake.policies] ne {}} {
        lappend args --policies=[shellescape [option xmake.policies]]
    }

    # A list of shell words: MacPorts joins it into the command line.
    return ${args}
}

proc xmake::add_depends {} {
    depends_build-delete    port:xmake
    depends_build-append    port:xmake
}
port::register_callback xmake::add_depends
