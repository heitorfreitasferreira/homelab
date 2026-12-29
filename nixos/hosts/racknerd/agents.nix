# Agentes do usuario htr: OpenCode e Anytype. Os dados e scripts privados do
# Geoffrey vivem em ~/.geoffrey, fora do repo.
# Os binarios vivem no home (instaladores proprios de cada um) e rodam pelo nix-ld.
# As unidades replicam as do Debian, com o PATH do NixOS no lugar de /usr/bin.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  home = "/home/htr";
  sysPath = "/run/wrappers/bin:/run/current-system/sw/bin";
  # Python do sistema com o que as rotinas e os scripts de ~/.geoffrey precisam:
  # certifi para HTTPS e websockets para o vagas-buscar falar com o CDP.
  geoffreyPy = pkgs.python3.withPackages (ps: with ps; [ certifi websockets ]);
  # Scripts do Geoffrey que estao no repo, com o Python do Nix no shebang.
  script =
    name: src:
    pkgs.writers.writePython3Bin name { doCheck = false; } (builtins.readFile src);
  cv = pkgs.writers.writePython3Bin "geoffrey-cv" {
    doCheck = false;
    libraries = with pkgs.python3Packages; [
      markdown
      weasyprint
    ];
  } (builtins.readFile ../../../scripts/geoffrey/geoffrey-cv);
in
{
  environment.systemPackages = [
    geoffreyPy
    (script "geoffrey-books" ../../../scripts/geoffrey/geoffrey-books)
    (script "geoffrey-mail" ../../../scripts/geoffrey/geoffrey-mail)
    (pkgs.writers.writePython3Bin "vagas-buscar" {
      doCheck = false;
      libraries = [ pkgs.python3Packages.websockets ];
    } (builtins.readFile ../../../scripts/vagas-buscar))
    cv
    pkgs.poppler-utils
  ]
  # Bot Screen do agente: tela virtual com Chromium visivel, um perfil por agente.
  # Nada sobe no boot: a tela so abre quando um agente usa o navegador.
  ++ (with pkgs; [
    tigervnc
    xfwm4
    xfce4-panel
    xfdesktop
    xfce4-settings
    xauth
    xdpyinfo
    setxkbmap
    xprop
    dejavu_fonts
    chromium
    # Temas de icone do Bot Screen (o launcher procura em /usr/share/icons e ~/.icons).
    papirus-icon-theme
    adwaita-icon-theme
    numix-icon-theme-circle
  ]);

  # A NixOS nao tem /usr/share/icons: o link põe os temas onde o launcher do Bot Screen
  # procura. Sem ele o dock e a area de trabalho ficam sem icone.
  systemd.tmpfiles.rules = [
    "L+ /home/htr/.icons - - - - /run/current-system/sw/share/icons"
  ];

  # O navegador dos bots sai pelo IP de casa (SOCKS do `casa`): o IP do racknerd e barrado
  # no Cloudflare do Indeed, Glassdoor, Catho, Jooble e Vagas.com.br. A politica vale para
  # o navegador do agente e para o icone Browser do dock, e o resto da VPS segue direto.
  environment.etc."chromium/policies/managed/proxy-casa.json".text = builtins.toJSON {
    ProxyMode = "fixed_servers";
    ProxyServer = "socks5://100.112.62.47:1080";
    # A VPS e a tailnet continuam diretas: so o que e internet sai pelo casa.
    ProxyBypassRules = "localhost,127.0.0.1,::1,100.64.0.0/10,*.ts.net";
  };

  # OpenCode com o Geoffrey e os subagentes. Escuta so em 127.0.0.1 e o acesso de fora e
  # pelo tunel nativo dele (`opencode pair --remote`, OpenTunnel), protegido por senha.
  # A senha fica em ~/.config/opencode/service.json, fora do git.
  systemd.services.opencode = {
    description = "OpenCode server";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      StartLimitIntervalSec = 60;
      StartLimitBurst = 5;
      ConditionPathExists = "${home}/.opencode/bin/opencode";
    };
    environment = {
      HOME = home;
      USER = "htr";
      LOGNAME = "htr";
      # node e python3 vem do Nix.
      PATH = lib.mkForce (
        lib.concatStringsSep ":" [
          "${home}/.opencode/bin"
          (lib.makeBinPath [
            pkgs.nodejs
            geoffreyPy
          ])
          "${home}/.local/bin"
          sysPath
        ]
      );
      TERM = "dumb";
    };
    serviceConfig = {
      Type = "simple";
      User = "htr";
      Group = "htr";
      WorkingDirectory = "${home}/homelab";
      ExecStart = "${home}/.opencode/bin/opencode serve --service";
      # O CLI para o servidor quando muda a config dele (`service set`, `pair --remote`).
      Restart = "always";
      RestartSec = 2;
      SuccessExitStatus = 143;
      MemoryHigh = "1536M";
      MemoryMax = "2G";
    };
  };

  # Os agentes usam `ssh racknerd` tambem no notebook. Aqui o nome volta para o proprio host.
  programs.ssh.extraConfig = ''
    Host racknerd
      HostName 127.0.0.1
      User htr
      IdentityFile ~/.ssh/homelab_agentes
      IdentitiesOnly yes
    Host casa
      HostName 100.112.62.47
      IdentityFile ~/.ssh/homelab_agentes
      IdentitiesOnly yes
  '';

  # Chave dos agentes, aceita so a partir do proprio host.
  users.users.htr.openssh.authorizedKeys.keys = [
    ''from="127.0.0.1,::1" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG6azFqPjf19Z3yPCj/G5UVyaQoEHqQ141FBqXH26rZo agentes@racknerd''
  ];

  # Anytype do Geoffrey (decisao 31), como servico de usuario com lingering.
  systemd.user.services.anytype = {
    description = "Anytype";
    wantedBy = [ "default.target" ];
    unitConfig = {
      ConditionUser = "htr";
      ConditionFileIsExecutable = "${home}/.local/bin/anytype";
      StartLimitIntervalSec = 5;
      StartLimitBurst = 10;
    };
    serviceConfig = {
      ExecStart = "${home}/.local/bin/anytype serve";
      Restart = "always";
      RestartSec = 120;
    };
  };
}
