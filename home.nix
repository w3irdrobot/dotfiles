{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Optional extras; flip and run `home-manager switch` to enable.
  bitcoin = false;

  dotfiles = "${config.home.homeDirectory}/projects/github.com/w3irdrobot/dotfiles";

  # Links point at the checkout, not the Nix store, so edits apply immediately.
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  # Keep Fedora's native OSD window and patch the two level indicators it hosts.
  osdImports = pkgs.runCommandLocal "kestrel-osd-imports" { } ''
    module="$out/org/kde/plasma/workspace/osd"
    mkdir -p "$module"
    cd "$module"
    tar -xf ${pkgs.kdePackages.plasma-workspace.src} --strip-components=3 \
      --wildcards '*/shell/qml/Osd*.qml'
    patch -p1 < ${./patches/kestrel-osd.patch}
    cp ${./plasma/osd/LevelIndicator.qml} LevelIndicator.qml
    ln -s /usr/lib64/qt6/qml/org/kde/plasma/workspace/osd/libplasmashell_osd.so .
    cat > qmldir <<'EOF'
    module org.kde.plasma.workspace.osd
    plugin plasmashell_osd
    Osd 254.0 Osd.qml
    OsdItem 254.0 OsdItem.qml
    EOF
  '';

  # Mirror files/<tool>/ into $HOME with one link per file, like `stow --no-folding`.
  linkTree =
    tool:
    let
      root = ./files + "/${tool}";
    in
    lib.listToAttrs (
      map (
        file:
        let
          relative = lib.removePrefix "${toString root}/" (toString file);
        in
        lib.nameValuePair relative { source = link "files/${tool}/${relative}"; }
      ) (lib.filesystem.listFilesRecursive root)
    );

  tools = [
    "bat"
    "curl"
    "ghostty"
    "git"
    "gnupg"
    "k9s"
    "kubie"
    "lazygit"
    "nix"
    "openssl"
    "plasma"
    "signal"
    "ssh"
    "tailscale"
    "vim"
    "vscodium"
    "wallpaper"
  ]
  ++ lib.optionals bitcoin [
    "bitcoin"
    "electrs"
  ];

in
{
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  programs.slipway = {
    enable = true;
    autostart.enable = true;
  };

  # Fedora integration: XDG_DATA_DIRS for desktop entries, fonts, and completions.
  targets.genericLinux.enable = true;
  fonts.fontconfig.enable = true;

  home.pointerCursor = {
    enable = true;
    name = "Kestrel-Cursors";
    size = 24;
    package =
      pkgs.runCommandLocal "kestrel-cursors"
        {
          nativeBuildInputs = [
            pkgs.python3
            pkgs.librsvg
            pkgs.xcursorgen
          ];
        }
        ''
          theme="$out/share/icons/Kestrel-Cursors"
          mkdir -p "$theme/cursors"
          cp ${./plasma/cursors}/index.theme "$theme/"
          python3 ${./plasma/cursors}/build.py "$theme/cursors"
        '';
  };

  home.packages =
    with pkgs;
    [
      bat
      bzip2
      difftastic
      dnsutils
      eza
      fd
      gh
      hugo
      jq
      just
      lazygit
      nixfmt
      openssl
      ripgrep
      shellcheck
      shfmt
      unzip
      vim
      wl-clipboard
      zip

      nerd-fonts.fira-code
      nerd-fonts.jetbrains-mono
    ]
    ++ lib.optionals bitcoin [
      electrs
      sparrow
    ];

  home.file = lib.mkMerge (
    map linkTree tools
    ++ [
      {
        # Lets plain `home-manager news`, `switch`, etc. find this flake.
        ".config/home-manager".source = config.lib.file.mkOutOfStoreSymlink dotfiles;
        ".local/share/kwin/effects/kestrel-focus" = {
          source = ./plasma/kestrel-focus;
          onChange = ''
            if /usr/bin/systemctl --user --quiet is-active plasma-kwin_wayland.service; then
              (
                effects=(/usr/bin/qdbus-qt6 org.kde.KWin /Effects)
                if [[ $("''${effects[@]}" org.kde.kwin.Effects.isEffectLoaded kestrel-focus) == true ]]; then
                  "''${effects[@]}" org.kde.kwin.Effects.unloadEffect kestrel-focus
                fi
                # KPackage can cache the old effect list for the first 20 seconds after login.
                for attempt in {1..25}; do
                  if [[ $("''${effects[@]}" org.kde.kwin.Effects.loadEffect kestrel-focus) == true ||
                        $("''${effects[@]}" org.kde.kwin.Effects.isEffectLoaded kestrel-focus) == true ]]; then
                    exit 0
                  fi
                  sleep 1
                done
                echo "KWin could not load the Kestrel focus outline" >&2
                exit 1
              )
            fi
          '';
        };
        ".local/share/kwin/tabbox/kestrel".source = ./plasma/kestrel-switcher;
        ".local/share/plasma/desktoptheme/Kestrel".source =
          pkgs.runCommandLocal "kestrel-plasma-style" { nativeBuildInputs = [ pkgs.libxslt ]; }
            ''
              cp -r ${./plasma/desktoptheme} "$out"
              chmod -R u+w "$out"
              mkdir -p "$out/solid/widgets"
              ln -s ../../widgets/panel-background.svg "$out/solid/widgets/panel-background.svg"
              tar -xOf ${pkgs.kdePackages.libplasma.src} --wildcards '*/src/desktoptheme/breeze/widgets/tasks.svg' |
                xsltproc ${./plasma/task-insets.xsl} - > "$out/widgets/tasks.svg"
            '';
        ".local/share/plasma/desktoptheme/Kestrel".onChange = ''
          if /usr/bin/systemctl --user --quiet is-active plasma-plasmashell.service; then
            # Plasma keeps using the old artwork when its selected style has the same name.
            /usr/bin/qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
              'if (theme === "Kestrel") { theme = "default"; theme = "Kestrel"; }'
          fi
        '';
        ".local/share/plasma/plasmoids/org.w3irdrobot.kestrel.mainbattery" = {
          source = ./plasma/kestrel-battery;
          onChange = ''
            if /usr/bin/systemctl --user --quiet is-active plasma-plasmashell.service; then
              /usr/bin/systemctl --user try-restart plasma-plasmashell.service
            fi
          '';
        };
        ".config/systemd/user/plasma-krunner.service.d/kestrel.conf" = {
          text = ''
            [Service]
            Environment=QT_SCALE_FACTOR=1.25
          '';
          onChange = ''
            if /usr/bin/systemctl --user --quiet is-active plasma-krunner.service; then
              /usr/bin/systemctl --user daemon-reload
              /usr/bin/systemctl --user try-restart plasma-krunner.service
            fi
          '';
        };
        ".config/systemd/user/plasma-plasmashell.service.d/kestrel-osd.conf" = {
          text =
            let
              plasmaShell = pkgs.writeShellScript "kestrel-plasmashell" ''
                export QML_IMPORT_PATH="${osdImports}''${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
                exec /usr/bin/plasmashell "$@"
              '';
            in
            ''
              [Service]
              ExecStart=
              ExecStart=${plasmaShell} --no-respawn
            '';
          onChange = ''
            if /usr/bin/systemctl --user --quiet is-active plasma-plasmashell.service; then
              /usr/bin/systemctl --user daemon-reload
              /usr/bin/systemctl --user try-restart plasma-plasmashell.service
            fi
          '';
        };
        ".local/share/plasma/plasmoids/org.w3irdrobot.kestrel.clock".source =
          pkgs.runCommandLocal "kestrel-digital-clock" { nativeBuildInputs = [ pkgs.jq ]; }
            ''
              tar -xf ${pkgs.kdePackages.plasma-workspace.src} --strip-components=3 \
                --wildcards '*/applets/digital-clock/*'
              mkdir -p "$out/contents/"{ui,config}
              mv config.qml main.xml "$out/contents/config/"
              mv *.qml "$out/contents/ui/"
              substituteInPlace "$out/contents/ui/DigitalClock.qml" \
                --replace-fail 'id: timeLabel' 'id: timeLabel
                              color: "#e5bf8d"'
              cp ${./plasma/calendar}/* "$out/contents/ui/"
              substituteInPlace "$out/contents/ui/CalendarView.qml" \
                --replace-fail 'viewHeader.height: calendar.headerHeight' 'viewHeader.height: calendar.headerHeight
                    CalendarPerch { monthView: parent }'
              jq '.KPackageStructure = "Plasma/Applet" | .KPlugin.Id = "org.w3irdrobot.kestrel.clock"
                | .KPlugin.Name = "Kestrel Digital Clock"' metadata.json > "$out/metadata.json"
            '';
        ".local/share/plasma/plasmoids/org.w3irdrobot.kestrel.clock".onChange = ''
          if /usr/bin/systemctl --user --quiet is-active plasma-plasmashell.service; then
            # An existing clock keeps its loaded QML after a packageUpdated signal.
            /usr/bin/systemctl --user try-restart plasma-plasmashell.service
          fi
        '';
        ".local/share/kwin/scripts/kestrel-workspace-numbers".source = ./plasma/kestrel-workspace-numbers;
        ".local/share/plasma/plasmoids/org.w3irdrobot.kestrel.messagepreviews" = {
          source = ./plasma/kestrel-message-previews;
          onChange = ''
            if /usr/bin/systemctl --user --quiet is-active plasma-plasmashell.service; then
              (
                plugin=org.w3irdrobot.kestrel.messagepreviews
                # KPackage caches the installed applets for the first 20 seconds of a session.
                for attempt in {1..25}; do
                  known=$(/usr/bin/qdbus-qt6 org.kde.plasmashell /PlasmaShell \
                    org.kde.PlasmaShell.evaluateScript "print(knownWidgetTypes.includes('$plugin'))")
                  if [[ "$known" == true ]]; then
                    exec /usr/bin/gdbus emit --session --object-path /KPackage/Plasma/Applet \
                      --signal org.kde.plasma.kpackage.packageUpdated "$plugin"
                  fi
                  sleep 1
                done
                echo "Plasma could not find $plugin" >&2
                exit 1
              )
            fi
          '';
        };
      }
    ]
  );

  # Environment and aliases live here so any shell Home Manager manages gets them.
  # Bash-only pieces (prompt, functions) stay in shell/.
  home.sessionVariables = {
    DOTFILES = dotfiles;
    EDITOR = "codium --wait";
    BROWSER = "brave-browser";
    # Bitwarden's SSH agent (enable it in the app), unless another agent is set.
    SSH_AUTH_SOCK = "\${SSH_AUTH_SOCK:-$HOME/.bitwarden-ssh-agent.sock}";
    DOCKER_BUILDKIT = "1";
    LS_COLORS = lib.concatStringsSep ":" [
      "ln=38;5;152"
      "di=38;5;110"
      "ex=38;5;152"
      "so=38;5;223"
      "pi=38;5;223"
      "bd=38;5;110"
      "cd=38;5;110"
      "*.txt=38;5;255"
      "*.md=38;5;255"
      "*.json=38;5;255"
      "*.yaml=38;5;255"
      "*.yml=38;5;255"
      "*.toml=38;5;255"
      "*.conf=38;5;255"
      "*.py=38;5;110"
      "*.sh=38;5;110"
      "*.js=38;5;110"
      "*.ts=38;5;110"
      "*.rs=38;5;110"
      "*.go=38;5;110"
      "*.jpg=38;5;223"
      "*.jpeg=38;5;223"
      "*.png=38;5;223"
      "*.gif=38;5;223"
      "*.webp=38;5;223"
      "*.svg=38;5;223"
      "*.zip=38;5;173"
      "*.tar=38;5;173"
      "*.gz=38;5;173"
      "*.xz=38;5;173"
      "*.bz2=38;5;173"
      "*.7z=38;5;173"
      "*.deb=38;5;173"
      "*.rpm=38;5;173"
    ];
  };
  home.sessionPath = [ "$HOME/.local/bin" ];

  home.shellAliases = {
    c = "clear";
    ".." = "cd ..";
    ls = "eza";
    ll = "eza -alhF --group-directories-first --color auto";
    find = "fd";
    lg = "lazygit";
    cat = "bat";
    # Avoid xdg-mime sniffing text as application/* (e.g. application/x-ruby) and omitting text/plain.
    clip = "wl-copy --type text/plain";
    # Cloud and Kubernetes tools live in a devShell, not on PATH.
    cloud = "nix develop ${dotfiles}#cloud";
    # Repository tasks from anywhere: dotfiles switch, update, bootstrap.
    dotfiles = "just --justfile ${dotfiles}/justfile";
  };

  programs.fzf.enable = true;
  programs.zoxide.enable = true;

  programs.bash = {
    enable = true;
    # Loads before fzf's completion hooks; also picks up Fedora's /usr/share completions.
    enableCompletion = true;
    historyControl = [ "ignoreboth" ];
    # Load session variables before shell/startup.sh so ~/.config/bash/variables.sh
    # can override them. The file only runs once per environment.
    initExtra = ''
      source "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
      source ${dotfiles}/shell/startup.sh
    '';
  };

  systemd.user.services.kestrel-desktop = {
    Unit = {
      Description = "Apply Kestrel to the Plasma desktop";
      After = [ "plasma-plasmashell.service" ];
      Requisite = [ "plasma-plasmashell.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = [
        "/usr/bin/qdbus-qt6 org.kde.KWin /KWin org.kde.KWin.reconfigure"
        "/usr/bin/plasma-apply-colorscheme Kestrel"
        "/usr/bin/plasma-apply-cursortheme ${config.home.pointerCursor.name}"
        "/usr/bin/plasma-apply-desktoptheme Kestrel"
        "/usr/bin/plasma-apply-wallpaperimage %h/.local/share/wallpapers/Kestrel-Perched.png"
        "${pkgs.python3.withPackages (ps: [ ps.dbus-python ])}/bin/python3 ${./plasma/global-shortcuts.py}"
        (pkgs.writeShellScript "apply-kestrel-panel" ''
          panel=(/usr/bin/qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript)
          # KPackage can keep the pre-switch applet list for 20 seconds after login.
          for attempt in {1..25}; do
            if [[ $("''${panel[@]}" 'print(knownWidgetTypes.includes("org.w3irdrobot.kestrel.clock"))') == true ]]; then
              exec "''${panel[@]}" "$(<${./plasma/kestrel-panel.js})"
            fi
            sleep 1
          done
          echo "Plasma could not find the Kestrel Digital Clock" >&2
          exit 1
        '')
      ];
    };
    Install.WantedBy = [ "plasma-workspace.target" ];
  };

  home.activation = {
    dolphinDetails = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run ${pkgs.python3}/bin/python3 ${./plasma/dolphin-details.py}
    '';
    kestrelFocus = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run /usr/bin/kwriteconfig6 --file breezerc --group Common --key OutlineEnabled --type bool false
      run /usr/bin/kwriteconfig6 --file kwinrc --group Plugins --key kestrel-focusEnabled --type bool true
    '';
    kestrelNotifications = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      notifications=(/usr/bin/kwriteconfig6 --notify --file plasmanotifyrc --group Notifications --key)
      run "''${notifications[@]}" PopupPosition TopRight
      run "''${notifications[@]}" PopupTimeout 4000
      run "''${notifications[@]}" LowPriorityPopups --type bool true
    '';
    kestrelWorkspaceNumbers = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run /usr/bin/kwriteconfig6 --file kwinrc --group Plugins --key kestrel-workspace-numbersEnabled --type bool true
    '';
    kestrelSwitcher = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      tabbox=(/usr/bin/kwriteconfig6 --file kwinrc --group TabBox --key)
      run "''${tabbox[@]}" LayoutName kestrel
      run "''${tabbox[@]}" ShowTabBox true
      run "''${tabbox[@]}" DesktopMode 1       # Current workspace
      run "''${tabbox[@]}" ApplicationsMode 0  # Each window gets a preview
      run "''${tabbox[@]}" MinimizedMode 0     # Include minimized windows
      run "''${tabbox[@]}" OrderMinimizedMode 0
      run "''${tabbox[@]}" SwitchingMode 0     # Most recently used first
      run "''${tabbox[@]}" ShowDesktopMode 0   # Only windows in the list
    '';
    kestrelRunner = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run /usr/bin/kwriteconfig6 --notify --file krunnerrc --group General \
        --key FreeFloating --type bool true
      for runner in baloosearch krunner_recentdocuments krunner_placesrunner locations; do
        run /usr/bin/kwriteconfig6 --notify --file krunnerrc --group Plugins \
          --key "''${runner}Enabled" --type bool false
      done
    '';
    batCache = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run ${pkgs.bat}/bin/bat cache --build
    '';
    kestrelLockWallpaper = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run /usr/bin/kwriteconfig6 --file kscreenlockerrc \
        --group Greeter --group Wallpaper --group org.kde.image --group General \
        --key Image "file://$HOME/.local/share/wallpapers/Kestrel-Map-Peel.png"
      run /usr/bin/kwriteconfig6 --file kscreenlockerrc \
        --group Greeter --key WallpaperPlugin org.kde.image
    '';
    # On a repeat switch the unit itself may be unchanged. Reapply the theme
    # in the running session even if the user has selected another wallpaper.
    kestrelDesktop =
      lib.hm.dag.entryAfter [ "reloadSystemd" "kestrelSwitcher" "kestrelFocus" "kestrelWorkspaceNumbers" ]
        ''
          if /usr/bin/systemctl --user --quiet is-active plasma-plasmashell.service; then
            run /usr/bin/systemctl --user start kestrel-desktop.service
          fi
        '';
    sshPermissions = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run chmod 0700 "$HOME/.ssh"
    '';
  };
}
