# VANTOR Hyprland — Nebula Bloom Anime Edition

VANTOR's native Wayland configuration bundle uses a navy/cyan palette, an original anime-inspired engineer character wallpaper, Hyprland window rules and key bindings, Waybar panel styling, Hyprpaper settings and a Foot terminal palette.

The `vantor-hyprland-theme` 0.3.0 package is published for x86_64 in the Nyan repository. It contains configuration and artwork only. It does **not** contain Hyprland, Waybar, Hyprpaper, Foot, Wayland libraries, Mesa, GPU drivers, portals or their runtime dependencies. Those components remain planned and must be built for VANTOR before the Wayland profile can be installed.

The packaged session entry launches:

```sh
Hyprland --config /usr/share/vantor/hyprland/hyprland.conf
```

The configuration starts Waybar and Hyprpaper using their packaged configuration files. Install all four runtime applications (Hyprland, Waybar, Hyprpaper and Foot), the Wayland/Mesa stack and the Hyprland portal backend before selecting the session. The wallpaper is installed as a PNG at `/usr/share/vantor/hyprland/nebula-bloom.png`.

The wallpaper is original vector artwork created for VANTOR. It is not a depiction of an existing anime character.
