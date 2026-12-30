#!/bin/sh
# Installs Veduta on Linux and macOS:
#
#   curl -fsSL https://raw.githubusercontent.com/miro-codes/veduta/main/install.sh | sh
#
# It fetches the program from the releases on GitHub, compares its checksum, and puts it into
# ~/.local/bin. Nothing needs administrator rights, and nothing else on your computer changes.
#
# VEDUTA_DIR      where to put the program instead
# VEDUTA_VERSION  which version to take, such as v0.1.0 (otherwise the newest)
set -eu

releases=https://github.com/miro-codes/veduta/releases
dir=${VEDUTA_DIR:-$HOME/.local/bin}

stop() {
    echo "Veduta was not installed: $1" >&2
    exit 1
}

# Does the processor have all of these abilities?
has() {
    for ability in "$@"; do grep -qw "$ability" /proc/cpuinfo || return 1; done
}

command -v curl >/dev/null || stop "this needs the program curl"

case "$(uname -s) $(uname -m)" in
"Linux x86_64")
    name=linux-x86_64
    if has avx512f avx512bw avx512cd avx512dq avx512vl avx512_vnni; then
        # Multiplies 64 bytes at once, twice as many as the others.
        name=linux-x86_64-avx512
    elif ! has avx2 bmi1 bmi2 fma f16c movbe; then
        # From before about 2013.
        name=linux-x86_64-compatible
    fi
    ;;
"Linux aarch64" | "Linux arm64")
    name=linux-arm64
    # From before about 2018, such as the Raspberry Pi 4.
    has asimddp asimdrdm atomics || name=linux-arm64-compatible
    ;;
"Darwin arm64") name=macos-arm64 ;;
"Darwin x86_64")
    name=macos-x86_64
    # An Apple chip says it is an Intel chip when the terminal runs in translation.
    [ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" != 1 ] || name=macos-arm64
    ;;
*) stop "there is no ready-made program for $(uname -s) on $(uname -m)" ;;
esac

if [ -n "${VEDUTA_VERSION:-}" ]; then
    from=$releases/download/$VEDUTA_VERSION
else
    from=$releases/latest/download
fi
file=veduta-$name.tar.gz

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
echo "Fetching $file ..."
curl -fsSL --retry 3 -o "$temp/$file" "$from/$file" || stop "could not fetch $from/$file"
curl -fsSL --retry 3 -o "$temp/SHA256SUMS" "$from/SHA256SUMS" || stop "could not fetch $from/SHA256SUMS"

cd "$temp"
if command -v sha256sum >/dev/null; then sum=$(sha256sum "$file"); else sum=$(shasum -a 256 "$file"); fi
grep -q "^${sum%% *}  $file\$" SHA256SUMS || stop "the file arrived damaged, please try again"

tar -xzf "$file"
mkdir -p "$dir"
cp veduta "$dir/.veduta-new"
if ! "$dir/.veduta-new" --version >/dev/null 2>&1; then
    rm -f "$dir/.veduta-new"
    stop "the program does not run on this computer. Please tell us at https://github.com/miro-codes/veduta/issues"
fi
mv -f "$dir/.veduta-new" "$dir/veduta"
echo "Installed $dir/veduta"
echo

case ":$PATH:" in
*":$dir:"*) command=veduta ;;
*)
    command=$dir/veduta
    echo "To start it by its name alone, add this line to the settings file of your shell (~/.bashrc or ~/.zshrc):"
    echo "  export PATH=\"$dir:\$PATH\""
    echo
    ;;
esac
echo "Try it:"
echo "  $command"
