# Sourced by the session start script (/defaults/startwm_wayland.sh) before KWin and Plasma
# start, so it applies to existing volumes too. There is no GPU on Railway, so Qt Quick drew
# through Mesa's llvmpipe; Qt's own software renderer does the same job and keeps the LLVM JIT
# and GL buffers out of plasmashell and every other Qt Quick app (plasmashell 209 -> 103 MB
# anonymous in testing). Unset QT_QUICK_BACKEND in your own
# ~/.config/plasma-workspace/env/*.sh to go back.
export QT_QUICK_BACKEND=software
