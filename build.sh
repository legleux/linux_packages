#!/usr/bin/env bash

set -euxo pipefail

script_dir=$(dirname "$0")

project="rippled"
version="3.0.0"
. /etc/os-release

case "$ID $ID_LIKE" in
  *rhel*|*fedora*)
    : echo "Red Hat-like"
    pkg_type="rpm"
    "${script_dir}/rpm.sh"
    pkg_mgr_install=(dnf install -y)
    ;;
  *debian*|*ubuntu*)
    : echo "Debian-ish"
    pkg_type="deb"
    "${script_dir}/deb.sh"
    pkg_mgr_install=(apt-get install -y)
    ;;
esac

# if [ "${pkg_type}" = "rpm" ]; then
#     # dnf -y install \
#     #     gpg \
#     #     rpm-sign \
#     #     rpm-build \
#     #     pinentry
#     #     rpmlint \
#     ## To find on all OS's
#     #"$(gpgconf --list-dirs libexecdir)"/gpg-preset-passphrase  --version
#     export workdir=$PWD

#     mkdir -p rpmbuild/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
#     pass_file=/root/.gnupg/gpg-pass.txt
#     echo "test" > "${pass_file}"
#     gpg_name="testy"
#     cat > ~/.rpmmacros <<RPMMACROS
#         # %packager test
#         %_topdir ${workdir}/rpmbuild
# RPMMACROS
#         # %_signature gpg
#         # %_gpg_name ${gpg_name}
#         # %__gpg /usr/bin/gpg
#         # %__gpg_sign_cmd %{__gpg} \
#         #     --batch \
#         #     --no-tty \
#         #     --pinentry-mode loopback \
#         #     --passphrase-file ${pass_file} \
#         #     -u "%{_gpg_name}" \
#         #     -sbo %{__signature_filename} %{__plaintext_filename}

#     arch=$(rpm --eval %_target_cpu)
#     mkdir -p ${workdir}/${project}-${version} && cd ${workdir}/${project}-${version}
#     cat > hello <<'SH'
#     #!/usr/bin/env bash
#     echo "hello, from ${project} ${version}!"
# SH
#     chmod +x hello

#     printf 'MIT\n' > LICENSE
#     printf '# Hello RPM\n' > README.md

#     cd ..
#     tar -czf $workdir/rpmbuild/SOURCES/${project}-${version}.tar.gz ${project}-${version}

#     cat > $workdir/rpmbuild/SPECS/${project}.spec <<SPEC
#     %global debug_package %{nil}
#     %global _prefix /opt/ripple

#     Name:           ${project}
#     Version:        ${version}
#     Release:        1%{?dist}
#     Summary:        Minimal hello world script

#     License:        MIT
#     URL:            https://example.invalid/hello
#     Source0:        %{name}-%{version}.tar.gz
#     BuildArch:      %_target_cpu


#     %description
#     Minimal hello world script.

#     %prep
#     %autosetup -n %{name}-%{version}

#     %build
#     # no build

#     %install
#     install -Dm0755 hello %{buildroot}%{_bindir}/hello

#     %files
#     %license LICENSE
#     %doc README.md
#     %{_bindir}/hello

#     %changelog
#     * Thu Oct 02 2025 You <you@example.com> - ${version}-1
#     - Initial package
# SPEC

#     rpmbuild \
#         -bb rpmbuild/SPECS/${project}.spec
#     pkg=rpmbuild/RPMS/${arch}/${project}-${version}-1.el9.${arch}.rpm
#     rpmsign --addsign ${pkg}

#     if rpm -Kv "${pkg}" | grep -q "Signature"; then
#         echo "Signed"
#     else
#         echo "Unsigned"
#     fi
# #########################################
# ############## FAKE DEB PKG #############
# #########################################

# elif [ "${pkg_type}" = "deb" ]; then

#     mkdir -p ${project}/usr/local/bin
#     mkdir ${project}/DEBIAN

#     cat >${project}/usr/local/bin/${project} <<EOF
#     #!/bin/sh
#     echo "Hello, from ${project}!"
# EOF
#     chmod 755 ${project}/usr/local/bin/${project}

#     arch=$(dpkg --print-architecture)
#     # arch=$(dpkg-architecture -qDEB_BUILD_ARCH)
#     cat >${project}/DEBIAN/control <<EOF
#     Package: ${project}
#     Version: $version
#     Section: base
#     Priority: optional
#     Architecture: $arch
#     Maintainer: You <you@example.com>
#     Description: Simple hello world
# EOF

#     pkg_name="${project}-${version}_${arch}.deb"
#     dpkg-deb --build ${project} $pkg_name

#     dpkg -i $pkg_name

#     fi
