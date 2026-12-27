{config, pkgs, lib, ...} :
let
  inherit (lib.generators) mkLuaInline;
  toLua = lib.generators.toLua {};

  mod = "SUPER";
  terminal = config.terminal.default;
  fileManager = "${pkgs.kdePackages.dolphin}/bin/dolphin";
  grim = "${pkgs.grim}/bin/grim";
  slurp = "${pkgs.slurp}/bin/slurp";
  satty = "${pkgs.satty}/bin/satty";
  lock = "hyprlock";
  menu = "wofi --show drun";
  screenshot = "${grim} -g \"$(${slurp})\" -t png - | ${satty} --filename -";

  # hl.bind(keys, dispatcher[, opts]); _args renders the multi-argument call.
  bind = keys: dsp: { _args = [ keys (mkLuaInline dsp) ]; };
  bindWith = opts: keys: dsp: { _args = [ keys (mkLuaInline dsp) opts ]; };

  exec = cmd: "hl.dsp.exec_cmd(${toLua cmd})";

  zoomBy = factor: ''function() hl.config({ cursor = { zoom_factor = math.max(1, hl.get_config("cursor.zoom_factor") * ${toLua factor}) } }) end'';

  # hy3's lua functions live under hl.plugin.hy3, which only exists once the plugin has been
  # loaded — and hl.plugin.load (see ./default.nix) loads it only after this file has been
  # evaluated. Referencing hl.plugin.hy3.* at the top level would therefore index nil, so
  # wrap each one in a function: hl.bind also accepts a callback, resolved at keypress time.
  hy3 = call: "function() hl.dispatch(hl.plugin.hy3.${call}) end";

  usingHy3 = config.hyprland.layout == "hy3";

  # hy3 nodes are not plain windows: closing a focused tab group with the stock dispatcher only
  # takes the visible window, whereas hy3:kill_active acts on the node.
  kill = if usingHy3 then hy3 "kill_active()" else "hl.dsp.window.close()";

  moveToWorkspace = n:
    if usingHy3
    then hy3 ''move_to_workspace("${toString n}")''
    else "hl.dsp.window.move({ workspace = ${toString n} })";

  workspace-bind = lib.concatMap (n: let key = toString (lib.mod n 10); in [
    (bind "${mod} + ${key}" "hl.dsp.focus({ workspace = ${toString n} })")
    (bind "${mod} + SHIFT + ${key}" (moveToWorkspace n))
  ]) (lib.range 1 10);

  workspace-to-monitor-bind = map (d: bind "CTRL + ${mod} + SHIFT + ${d}" ''hl.dsp.workspace.move({ monitor = "${builtins.substring 0 1 d}" })'') [
    "right"
    "left"
    "up"
    "down"
  ];

  base-bind = [
    (bind "${mod} + Return" (exec terminal))
    (bind "${mod} + SHIFT + Q" kill)
    (bind "${mod} + SHIFT + R" (exec "hyprctl reload"))
    (bind "${mod} + F" "hl.dsp.window.fullscreen()")
    (bind "${mod} + M" "hl.dsp.exit()")
    (bind "${mod} + E" (exec fileManager))
    (bind "${mod} + V" ''hl.dsp.window.float({ action = "toggle" })'')
    (bind "${mod} + D" (exec menu))
    (bind "${mod} + P" "hl.dsp.window.pin()")
    # (bind "${mod} + J" ''hl.dsp.layout("togglesplit")'')
    (bind "${mod} + L" (exec lock))
    (bind "Print" (exec screenshot))
    (bind "${mod} + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
    (bind "${mod} + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')

    # Example special workspace (scratchpad)
    (bind "${mod} + minus" ''hl.dsp.workspace.toggle_special("magic")'')
    (bind "${mod} + SHIFT + minus" ''hl.dsp.window.move({ workspace = "special:magic" })'')

    # Zoom
    (bind "${mod} + SHIFT + CTRL + mouse_down" (zoomBy 1.2))
    (bind "${mod} + SHIFT + CTRL + mouse_up" (zoomBy 0.8))
  ];

  #https://git.outfoxxed.me/outfoxxed/nixnew/src/branch/master/modules/hyprland/hyprland.conf
  hy3-bind = [
    (bind "${mod} + a" (hy3 ''change_focus("raise")''))
    (bind "${mod} + SHIFT + a" (hy3 ''change_focus("lower")''))
    (bind "${mod} + g" (hy3 ''make_group("tab")''))
    (bind "${mod} + tab" (hy3 "toggle_focus_layer()"))

    # i3 split-orientation reflexes. i3 puts these on mod+h / mod+v / mod+e, but mod+V is
    # togglefloating and mod+E is the file manager here, so only mod+h keeps its i3 key.
    (bind "${mod} + SHIFT + h" (hy3 ''make_group("h")''))
    (bind "${mod} + SHIFT + v" (hy3 ''make_group("v")''))
    (bind "${mod} + SHIFT + e" (hy3 ''change_group("opposite")''))
    (bind "${mod} + SHIFT + g" (hy3 ''change_group("untab")''))
    (bind "${mod} + SHIFT + f" (hy3 ''expand("maximize")''))

    # Move focus with mod + arrow keys
    (bind "${mod} + left" (hy3 ''move_focus("l")''))
    (bind "${mod} + right" (hy3 ''move_focus("r")''))
    (bind "${mod} + up" (hy3 ''move_focus("u")''))
    (bind "${mod} + down" (hy3 ''move_focus("d")''))

    (bind "${mod} + CTRL + left" (hy3 ''move_focus("l", { visible = true, warp = false })''))
    (bind "${mod} + CTRL + right" (hy3 ''move_focus("r", { visible = true, warp = false })''))
    (bind "${mod} + CTRL + up" (hy3 ''move_focus("u", { visible = true, warp = false })''))
    (bind "${mod} + CTRL + down" (hy3 ''move_focus("d", { visible = true, warp = false })''))

    # Move window with mod + SHIFT + arrow keys
    (bind "${mod} + SHIFT + left" (hy3 ''move_window("l", { once = true })''))
    (bind "${mod} + SHIFT + right" (hy3 ''move_window("r", { once = true })''))
    (bind "${mod} + SHIFT + up" (hy3 ''move_window("u", { once = true })''))
    (bind "${mod} + SHIFT + down" (hy3 ''move_window("d", { once = true })''))

    # NOTE the upstream hy3 reference config also binds mod+CTRL+SHIFT+arrows to
    # move_window(..., visible). Those are deliberately dropped: they collide with the
    # workspace-to-monitor binds above (same modmask+key, just written in a different order),
    # and Hyprland silently keeps only one — --verify-config does not report duplicates.
  ];

  dwindle-bind = [
    # Move focus with mod + arrow keys
    (bind "${mod} + left" ''i3move.focus("l")'')
    (bind "${mod} + right" ''i3move.focus("r")'')
    (bind "${mod} + up" ''i3move.focus("u")'')
    (bind "${mod} + down" ''i3move.focus("d")'')

    # Move window with mod + SHIFT + arrow keys
    (bind "${mod} + SHIFT + left" ''i3move.move("l")'')
    (bind "${mod} + SHIFT + right" ''i3move.move("r")'')
    (bind "${mod} + SHIFT + up" ''i3move.move("u")'')
    (bind "${mod} + SHIFT + down" ''i3move.move("d")'')

    (bind "${mod} + G" "hl.dsp.group.toggle()")
  ];

  final-bind =
    base-bind ++ workspace-bind ++ workspace-to-monitor-bind ++ (if usingHy3 then hy3-bind else dwindle-bind);
in
{
  # hy3 does its own group-aware focus/move, so the helper is dwindle-only.
  # Still deployed to ~/.config/hypr for editor tooling and `hyprctl repl`.
  xdg.configFile."hypr/i3move.lua" = lib.mkIf (!usingHy3) { source = ./i3move.lua; };

  wayland.windowManager.hyprland.settings = lib.mkMerge [
    (lib.mkIf (!usingHy3) {
      # `_var` renders as a `local` ahead of every hl.* call, so the binds below can use it.
      # dofile by store path, not require: Hyprland derives package.path from the
      # symlink-resolved hyprland.lua, i.e. /nix/store, so require("i3move") misses it.
      i3move = { _var = mkLuaInline ''dofile("${./i3move.lua}")''; };
    })
    {

    bind = final-bind

      # Move/resize windows with mod + LMB/RMB and dragging
      ++ map (b: bindWith { mouse = true; } b.keys b.dsp) [
        { keys = "${mod} + mouse:272"; dsp = "hl.dsp.window.drag()"; }
        { keys = "${mod} + mouse:273"; dsp = "hl.dsp.window.resize()"; }
      ]

      # Requires playerctl
      ++ map (b: bindWith { locked = true; } b.keys b.dsp) [
        { keys = "XF86AudioNext"; dsp = exec "playerctl next"; }
        { keys = "XF86AudioPause"; dsp = exec "playerctl play-pause"; }
        { keys = "XF86AudioPlay"; dsp = exec "playerctl play-pause"; }
        { keys = "XF86AudioPrev"; dsp = exec "playerctl previous"; }
      ]

      # Laptop multimedia keys for volume and LCD brightness
      ++ map (b: bindWith { locked = true; repeating = true; } b.keys b.dsp) [
        { keys = "XF86AudioRaiseVolume"; dsp = exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"; }
        { keys = "XF86AudioLowerVolume"; dsp = exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"; }
        { keys = "XF86AudioMute"; dsp = exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; }
        { keys = "XF86AudioMicMute"; dsp = exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"; }
        { keys = "XF86MonBrightnessUp"; dsp = exec "brightnessctl s 10%+"; }
        { keys = "XF86MonBrightnessDown"; dsp = exec "brightnessctl s 10%-"; }
      ];
    }
  ];
}
