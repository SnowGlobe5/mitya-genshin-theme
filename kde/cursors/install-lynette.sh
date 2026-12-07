#!/usr/bin/env bash
set -e

SRC="${1:-.}"
DEST="$HOME/.icons/Mitya-Lynette"

if ! command -v win2xcur > /dev/null; then
    echo "win2xcur not found. Install it with: pip install --user win2xcur"
    exit 1
fi

link_cursor() {
    local target=$1
    shift
    for name in "$@"; do
        ln -sf "$target" "$name"
    done
}

rm -rf "$DEST"
mkdir -p "$DEST/cursors"

win2xcur "$SRC"/*.ani -o "$DEST/cursors"

cd "$DEST/cursors"

link_cursor Normal default left_ptr arrow top_left_arrow
link_cursor Help help question_arrow whats_this left_ptr_help 5c6cd98b3f3ebcb1f9c7f1c204630408 d9ce0ab605698f320427677b458ad60b
link_cursor Working progress left_ptr_watch half-busy 08e8e1c95fe2fc01f976f1e063a24ccd 3ecb610c1bf2410f44200f48c40d3599
link_cursor Busy wait watch
link_cursor Cross crosshair cross tcross
link_cursor Text text xterm ibeam
link_cursor Hand pencil draft
link_cursor Unavail not-allowed no-drop forbidden crossed_circle circle 03b6e0fcb3499374a867c041f52298f0
link_cursor Vert ns-resize size_ver sb_v_double_arrow v_double_arrow n-resize s-resize row-resize top_side bottom_side 00008160000006810000408080010102
link_cursor Horz ew-resize size_hor sb_h_double_arrow h_double_arrow e-resize w-resize col-resize left_side right_side 028006030e0e7ebffc7f7070c0600140
link_cursor Diag1 nwse-resize size_fdiag fd_double_arrow nw-resize se-resize top_left_corner bottom_right_corner c7088f0f3e6c8088236ef8e1e3e70000
link_cursor Diag2 nesw-resize size_bdiag bd_double_arrow ne-resize sw-resize top_right_corner bottom_left_corner fcf1c3c7cd4491d801f1e1c78f100000
link_cursor Move move all-scroll size_all fleur 4498f0e0c1937ffe01fd06f973665830 9081237383d90e509aa00f00170e968f
link_cursor Link pointer hand1 hand2 pointing_hand 9d800788f1b08800ae810202380a0822 e29285e634086352946a0e7090d73106
link_cursor Alt up-arrow up_arrow center_ptr

cat > "$DEST/index.theme" <<EOF
[Icon Theme]
Name=Mitya-Lynette
Comment=Mitya cursors by Lynette (qwuotie)
Inherits=breeze_cursors
EOF

echo "Installed to $DEST"