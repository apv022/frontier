#!/bin/sh
# Frontier installer for x86-64 Linux. Review this file before running it.
# A complete function prevents a truncated download from running half a script.
install_frontier() (
    set -eu
    umask 077
    export LC_ALL=C
    unset UNZIP UNZIPOPT ZIPINFO ZIPINFOOPT
    die() { printf 'Frontier: %s\n' "$*" >&2; exit 1; }

    tag=v0.1.0-alpha.1
    digest=342d40b8301a7dad17075dd5fa5610eefa1b7d8f4a26d5db49ab92debcaa065a
    url="https://github.com/apv022/frontier/releases/download/$tag/Frontier-Linux.zip"
    case "$digest" in ''|*[!a-f0-9]*) die 'Missing release checksum.';; esac
    [ "${#digest}" = 64 ] || die 'Invalid release checksum.'
    [ "$(id -u)" != 0 ] || die 'Run this as your own user, without sudo.'
    [ "$(uname -s):$(uname -m)" = Linux:x86_64 ] || die 'This release needs Linux x86-64.'
    for cmd in curl unzip sha256sum cmp mktemp grep mv; do
        command -v "$cmd" >/dev/null || die "Missing $cmd. Install it and retry."
    done

    case ${HOME-} in /*) ;; *) die 'HOME must be an absolute path.';; esac
    case "$HOME" in *[![:print:]]*|*'"'*|*'$'*|*'%'*|*'\'*|*'`'*)
        die 'HOME contains characters unsupported by the desktop launcher.';;
    esac
    root="$HOME/.local/opt/frontier"
    bin="$HOME/.local/bin"
    apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
    case "$apps" in /*) ;; *) die 'XDG_DATA_HOME must be absolute.';; esac
    launch="$bin/frontier"
    desktop="$apps/frontier.desktop"
    mark='# Managed by the Frontier Linux installer'
    for path in "$launch" "$desktop"; do
        if [ -e "$path" ] || [ -L "$path" ]; then
            [ -f "$path" ] && [ ! -L "$path" ] && grep -Fxq "$mark" "$path" ||
                die "Refusing to overwrite unrelated file $path"
        fi
    done
    mkdir -p "$root" "$bin" "$apps"
    stage=$(mktemp -d "$root/.stage.XXXXXXXX")
    exe=''
    icon=''
    cleanup() {
        [ -z "$exe" ] || rm -f -- "$exe"
        [ -z "$icon" ] || rm -f -- "$icon"
        rm -rf -- "$stage"
    }
    trap cleanup EXIT
    trap 'exit 1' HUP INT TERM

    printf 'Downloading Frontier %s…\n' "$tag"
    curl -q --proto '=https' --proto-redir '=https' -fsSL --retry 2 \
        --connect-timeout 20 --max-time 600 -o "$stage/game.zip" "$url" </dev/null ||
        die 'Download failed. The installed version is unchanged.'
    actual=$(sha256sum < "$stage/game.zip")
    [ "${actual%% *}" = "$digest" ] || die 'SHA-256 mismatch. Nothing was extracted.'
    unzip -q "$stage/game.zip" 'linux/*' -d "$stage" </dev/null ||
        die 'Release archive is incomplete.'
    version="$tag-$digest"
    dest="$root/$version"
    for name in Frontier.x86_64 Frontier.pck Play.sh Wayland.sh Readme.txt; do
        file="$stage/linux/$name"
        [ -s "$file" ] && [ -f "$file" ] && [ ! -L "$file" ] ||
            die "Missing or invalid $name"
    done
    chmod 700 "$stage/linux/Frontier.x86_64" "$stage/linux/Play.sh" "$stage/linux/Wayland.sh"
    if [ -d "$dest" ] && [ ! -L "$dest" ]; then
        for file in "$stage/linux/"*; do
            other="$dest/${file##*/}"
            [ -f "$other" ] && [ ! -L "$other" ] && cmp -s "$file" "$other" ||
                die "Modified installation in $dest. Move it aside and retry."
        done
        chmod 700 "$dest/Frontier.x86_64" "$dest/Play.sh" "$dest/Wayland.sh"
    else
        mv -T "$stage/linux" "$dest"
    fi

    # Leave earlier versions in place. A running game keeps its own assets.
    exe=$(mktemp "$bin/.frontier.XXXXXXXX")
    {
        printf '%s\n' '#!/bin/sh' "$mark"
        printf 'cd "$HOME/.local/opt/frontier/%s" || exit 1\n' "$version"
        printf '%s\n' 'exec ./Frontier.x86_64 --max-fps 60 -- "$@"'
    } > "$exe"
    chmod 700 "$exe"
    icon=$(mktemp "$apps/.frontier.XXXXXXXX")
    cat > "$icon" <<EOF
[Desktop Entry]
$mark
Type=Application
Name=Frontier
Comment=Explore and build in a painterly open world
Exec="$launch"
Terminal=false
Categories=Game;AdventureGame;
Icon=applications-games
EOF
    mv -fT "$exe" "$launch"
    exe=''
    mv -fT "$icon" "$desktop"
    icon=''
    printf 'Installed Frontier %s. Launch from Applications or run "%s".\n' "$tag" "$launch"
    case ":${PATH-}:" in
        *":$bin:"*) ;;
        *) printf '%s\n' 'To use the frontier command in your shell, run export PATH="$HOME/.local/bin:$PATH"';;
    esac
)
install_frontier
