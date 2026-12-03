# Jellyfin para o Live TV da Mi Box. A lista de canais nao e escrita a mao: a
# rotina jellyfin-playlist baixa as fontes M3U, testa cada stream pelo proxy do
# casa (IP residencial, porque canal geobloqueado responderia errado a partir da
# VPS) e grava so os que respondem. O sintonizador aponta para o arquivo, entao
# a lista pode mudar sem reconfigurar nada.
{ pkgs, ... }:
let
  d = "/srv/jellyfin";
  rotina = pkgs.writers.writePython3Bin "jellyfin-playlist" {
    doCheck = false;
  } (builtins.readFile ../../../scripts/jellyfin-playlist);
in
{
  virtualisation.oci-containers.containers.jellyfin = {
    image = "docker.io/jellyfin/jellyfin@sha256:7da5184caa38c553f219f6772476540081f392a68049e2b68c923f6daf877f8e";
    ports = [ "127.0.0.1:8096:8096" ];
    volumes = [
      "${d}/config:/config"
      "${d}/cache:/cache"
      "${d}/playlists:/data/playlists"
    ];
    environment = {
      TZ = "America/Sao_Paulo";
      # O healthcheck da imagem usa esta variavel; sem ela o curl chama uma URL vazia
      # e o container fica unhealthy, o que derruba o switch do comin.
      HEALTHCHECK_URL = "http://localhost:8096/health";
    };
    extraOptions = [ "--network=apps" "--memory=640m" "--health-start-period=180s" ];
  };

  systemd.services.jellyfin-playlist = {
    description = "Atualiza a lista de canais IPTV do Jellyfin";
    after = [ "network-online.target" "podman-jellyfin.service" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${rotina}/bin/jellyfin-playlist";
      Environment = [ "PLAYLIST_SAIDA=${d}/playlists/brasil.m3u" ];
      TimeoutStartSec = "900";
    };
  };

  systemd.timers.jellyfin-playlist = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 00/6:20:00";
      Persistent = true;
      RandomizedDelaySec = "10m";
    };
  };
}
