# Copia diaria cifrada no R2 com restic: dados dos apps, home do htr e estado da Tailscale.
# Antes de cada copia: dumps do Postgres (o nativo e o embutido no readmeabook) e
# snapshots consistentes dos SQLite que ficam abertos o tempo todo.
# O Postgres nativo tambem tem WAL continuo pelo wal-g (postgres.nix).
{ config, pkgs, ... }:
let
  dumps = "/var/backup";
  sqliteSnap = pkgs.writeShellScript "sqlite-snapshots" ''
    set -eu
    out=${dumps}/sqlite
    mkdir -p "$out"
    for f in \
      /home/htr/.local/share/opencode/opencode.db \
      /srv/audiobooks/abs-config/absdatabase.sqlite \
      /srv/audiobooks/prowlarr/prowlarr.db \
      /srv/pihole/etc/pihole-FTL.db; do
      [ -f "$f" ] || continue
      n=$(echo "$f" | tr / _)
      ${pkgs.sqlite}/bin/sqlite3 "file:$f?mode=ro" ".backup '$out/$n'"
    done
  '';
in
{
  services.postgresqlBackup = {
    enable = true;
    databases = [
      "app"
      "securo"
    ];
    location = "${dumps}/postgresql";
    compression = "zstd";
    startAt = "*-*-* 03:00:00";
  };

  services.restic.backups.r2 = {
    initialize = true;
    repository = "s3:https://8ef031572e6694f614275029be68313a.r2.cloudflarestorage.com/htr-backups/restic/racknerd";
    passwordFile = config.sops.secrets."restic_password".path;
    environmentFile = config.sops.templates."restic.env".path;
    paths = [
      "/srv"
      "/home/htr"
      "/var/lib/tailscale"
      dumps
    ];
    exclude = [
      # Reinstalaveis ou rebaixaveis.
      "/srv/audiobooks/library"
      "/srv/audiobooks/downloads"
      "/srv/audiobooks/readmeabook/pgdata"
      "/srv/nextcloud/html/apps"
      "/srv/nextcloud/html/core"
      "/srv/nextcloud/html/3rdparty"
      "/srv/nextcloud/html/dist"
      "/srv/nextcloud/html/lib"
      "/srv/nextcloud/html/data/nextcloud.log"
      "/home/htr/.cache"
      "/home/htr/.npm"
      "/home/htr/.opencode"
      "/home/htr/.local/share/claude"
      "/home/htr/.local/share/uv"
    ];
    backupPrepareCommand = ''
      set -eu
      ${sqliteSnap}
      mkdir -p ${dumps}/readmeabook
      ${pkgs.podman}/bin/podman exec readmeabook su postgres -c 'pg_dump -Fc -d readmeabook' \
        > ${dumps}/readmeabook/readmeabook.dump.tmp
      mv ${dumps}/readmeabook/readmeabook.dump.tmp ${dumps}/readmeabook/readmeabook.dump
    '';
    timerConfig = {
      OnCalendar = "*-*-* 03:30:00";
      Persistent = true;
      RandomizedDelaySec = "10m";
    };
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 6"
    ];
  };

  # Config do HA no casa: tar gerado la com sudo, sem banco vivo nem caches,
  # gravado em arquivo temporario e renomeado para entrar atomico no restic das 03:30.
  systemd.services.ha-backup = {
    description = "Backup do config do Home Assistant do casa";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    environment.HOME = "/home/htr";
    path = [
      pkgs.coreutils
      pkgs.gnutar
      pkgs.openssh
    ];
    serviceConfig = {
      Type = "oneshot";
      User = "htr";
      Group = "htr";
    };
    script = ''
      set -eu
      dir=/home/htr/ha-backup
      mkdir -p "$dir"
      tmp=$(mktemp "$dir/.ha-config.tgz.tmp.XXXXXX")
      trap 'rm -f "$tmp"' EXIT
      set +e
      ssh -o BatchMode=yes -o ConnectTimeout=15 home@casa \
        'sudo -n tar --warning=no-file-changed -czf - -C /var/lib/homeassistant \
          --exclude="./home-assistant_v2.db*" \
          --exclude="./home-assistant.log*" \
          --exclude="./.cache" \
          --exclude="./deps" \
          --exclude="./tts" \
          --exclude="./backups" \
          --exclude="__pycache__" \
          --exclude="*/__pycache__" \
          .' > "$tmp"
      rc=$?
      set -e
      # tar sai 1 quando um arquivo muda durante a leitura. Aceita se a copia veio nao vazia.
      if [ "$rc" -gt 1 ] || [ ! -s "$tmp" ]; then
        echo "ha-backup: tar via ssh falhou (rc=$rc)" >&2
        exit 1
      fi
      mv "$tmp" "$dir/ha-config.tgz"
      trap - EXIT
    '';
  };
  systemd.timers.ha-backup = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 03:00:00";
      Persistent = true;
    };
  };

  sops.secrets."restic_password" = { };
  sops.templates."restic.env".content = ''
    AWS_ACCESS_KEY_ID=${config.sops.placeholder."r2_backups_access_key_id"}
    AWS_SECRET_ACCESS_KEY=${config.sops.placeholder."r2_backups_secret_access_key"}
    AWS_DEFAULT_REGION=auto
  '';

  # O postgresqlBackup nao cria o diretorio de destino e o servico roda como postgres.
  # /var/backup precisa de travessia para o postgres chegar em postgresql/ (0700 dele).
  systemd.tmpfiles.rules = [
    "d ${dumps} 0755 root root -"
    "d ${dumps}/postgresql 0700 postgres postgres -"
    "d ${dumps}/readmeabook 0750 root root -"
    "d ${dumps}/sqlite 0750 root root -"
  ];
}
