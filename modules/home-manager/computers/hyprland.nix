{pkgs, ...}: {
  wayland.windowManager.hyprland = let
    startupScript = pkgs.writeShellScriptBin "post-hyprland-startup" ''
      # --- Startup script for Hyprland session ---

      # Give Wayland a moment to settle
      sleep 1

      ${pkgs.awww}/bin/awww-daemon &

      # Wait for awww to be ready
      sleep 1

      ${pkgs.mako}/bin/mako &
      ${pkgs.wlsunset}/bin/wlsunset -l 40.7128 -L -74.0060 -t 3500 -T 6500 &

    '';
    grimblast = "${pkgs.grimblast}/bin/grimblast";
    satty = "${pkgs.satty}/bin/satty";
    wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
  in {
    enable = true;
    systemd.enable = true;
    # Hyprland >= 0.57 only reads hyprland.lua; hyprland.conf is ignored.
    configType = "lua";

    extraConfig = ''
      local mod = "SUPER"

      hl.on("hyprland.start", function()
        hl.exec_cmd("${startupScript}/bin/post-hyprland-startup")
      end)

      ---- Monitors ----
      hl.monitor({ output = "DP-3",     mode = "2560x1440@143.97", position = "0x0",    scale = 1 })
      hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@143.98", position = "2560x0", scale = 1 })

      ---- Workspaces ----
      hl.workspace_rule({ workspace = "1", default = true })

      ---- Options ----
      hl.config({
        input = {
          kb_options = "caps:escape",
        },
        decoration = {
          rounding = 16,
        },
      })

      ---- Binds ----
      hl.bind(mod .. " + Q", hl.dsp.exec_cmd("ghostty"))
      hl.bind(mod .. " + W", hl.dsp.exec_cmd("waybar"))
      hl.bind(mod .. " + C", hl.dsp.window.close())
      hl.bind(mod .. " + M", hl.dsp.exit())
      hl.bind("ALT + TAB", hl.dsp.exec_cmd("rofi -show drun -show-icons"))

      -- Screenshots: Print = region to clipboard, Shift+Print = region into satty to annotate
      hl.bind("Print", hl.dsp.exec_cmd("${grimblast} --freeze copy area"))
      hl.bind("SHIFT + Print", hl.dsp.exec_cmd("${grimblast} --freeze save area - | ${satty} --filename - --copy-command ${wlCopy} --early-exit"))

      hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ workspace = "+1" }))
      hl.bind(mod .. " + SHIFT + left",  hl.dsp.window.move({ workspace = "-1" }))
      for i = 1, 5 do
        hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
      end

      -- Trying to keep keybinds consistent between work and PC
      hl.bind(mod .. " + CTRL + ALT + left",  hl.dsp.window.move({ direction = "left" }))
      hl.bind(mod .. " + CTRL + ALT + up",    hl.dsp.window.move({ direction = "up" }))
      hl.bind(mod .. " + CTRL + ALT + right", hl.dsp.window.move({ direction = "right" }))
      hl.bind(mod .. " + CTRL + ALT + down",  hl.dsp.window.move({ direction = "down" }))
    '';
  };
}
