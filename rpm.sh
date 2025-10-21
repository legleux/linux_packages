#!/usr/bin/env bash
set -xe
dnf -y install \
    rpm-build \
#     gpg \
#     rpm-sign \
#     pinentry
#     rpmlint \
## To find on all OS's
#"$(gpgconf --list-dirs libexecdir)"/gpg-preset-passphrase  --version
export workdir=$PWD

mkdir -p rpmbuild/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}

## For signing
# pass_file=/root/.gnupg/gpg-pass.txt
# echo "test" > "${pass_file}"
# gpg_name="testy"
cat > ~/.rpmmacros <<RPMMACROS
    # %packager test
    %_topdir ${workdir}/rpmbuild
RPMMACROS
    # %_signature gpg
    # %_gpg_name ${gpg_name}
    # %__gpg /usr/bin/gpg
    # %__gpg_sign_cmd %{__gpg} \
    #     --batch \
    #     --no-tty \
    #     --pinentry-mode loopback \
    #     --passphrase-file ${pass_file} \
    #     -u "%{_gpg_name}" \
    #     -sbo %{__signature_filename} %{__plaintext_filename}

arch=$(rpm --eval %_target_cpu)
mkdir -p ${workdir}/rippled-3.0.0 && cd ${workdir}/rippled-3.0.0
cat > hello <<'SH'
#!/usr/bin/env bash
echo "hello, from rippled!"
SH
chmod +x hello

printf 'MIT\n' > LICENSE
printf '# Hello RPM\n' > README.md

cd ..
tar -czf $workdir/rpmbuild/SOURCES/rippled-3.0.0.tar.gz rippled-3.0.0

cat > $workdir/rpmbuild/SPECS/rippled.spec <<'SPEC'
%global debug_package %{nil}
%global _prefix /opt/ripple

Name:           rippled
Version:        3.0.0
Release:        1%{?dist}
Summary:        Minimal hello world script

License:        MIT
URL:            https://example.invalid/hello
Source0:        %{name}-%{version}.tar.gz
BuildArch:      %_target_cpu


%description
Minimal hello world script.

%prep
%autosetup -n %{name}-%{version}

%build
# no build

%install
install -Dm0755 hello %{buildroot}%{_bindir}/hello

%files
%license LICENSE
%doc README.md
%{_bindir}/hello

%changelog
* Thu Oct 02 2025 You <you@example.com> - 3.0.0-1
- Initial package
SPEC

rpmbuild \
    -bb rpmbuild/SPECS/rippled.spec
#pkg=rpmbuild/RPMS/${arch}/rippled-3.0.0-1.el9.${arch}.rpm
#rpmsign --addsign ${pkg}

#if rpm -Kv "${pkg}" | grep -q "Signature"; then
#    echo "Signed"
#else
#    echo "Unsigned"
#fi
