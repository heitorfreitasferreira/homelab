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
    };
    extraOptions = [ "--network=apps" "--memory=640m" "--no-healthcheck" ];
  };

  systemd.services.jellyfin-playlist = {
    description = "Atualiza a lista de canais IPTV do Jellyfin";
    after = [ "network-online.target" "podman-jellyfin.service" ];
    wants = [ "network-online.target" ];
    # O script chama curl; o PATH da unidade e minimo.
    path = [ pkgs.curl ];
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
