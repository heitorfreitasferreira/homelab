# Torrentio no Stremio da TV: sintoma de DNS

Runbook do erro `Failed to fetch: error sending request for url` ao instalar o
addon do Torrentio no Stremio de uma TV com Android TV. O inventario de IPs,
MACs e credenciais da rede fica no Anytype, space `mrtfui`, objeto "Rede local da
casa". Aqui so o metodo.

## Sintoma

A tela "Adicionar Addon" aceita a URL do manifest e, ao confirmar, mostra
`Failed to fetch`. No `adb`, `ping` e `nc` respondem `unknown host`.

## Diagnostico

1. Confirmar que o dominio resolve fora da TV: `dig +short torrentio.strem.fun`
   no notebook ou na VPS.
2. Comparar o resolver de cada lado. O notebook pode estar em `1.1.1.1` ou
   `8.8.8.8` enquanto a TV usa o DNS que o DHCP entrega, herdado do WAN do
   provedor.
3. Ler o DNS real da TV, nao o que o app mostra:
   `adb shell dumpsys connectivity | grep -oE 'DnsAddresses: \[[^]]*\]'`.
4. Testar o resolver do roteador: `dig +short @<gateway> torrentio.strem.fun`.
   Vazio significa bloqueio ou resolver quebrado no caminho.

## O que nao resolve

- DNS privado (DoT) no Android TV: o sistema testa o tunel e volta o
  `private_dns_mode` para `null`.
- DNS Override no WAN da ONT de operadora: o bloco IPv4 fica `display:none`
  quando o perfil TR069 do provedor trava a conexao.
- Campo de DNS no DHCP da ONT: normalmente nao existe, o DNS vem do WAN.

## O que resolve

1. IP estatico na propria TV, com DNS `1.1.1.1` e `8.8.8.8`. Em Android TV:
   Wi-Fi, rede, Configuracoes de IP, Estatico. Os campos sao um por tela e vem
   preenchidos com o texto de exemplo, entao limpe antes de digitar.
2. Reservar o IP escolhido no DHCP do roteador por MAC, para nao colidir com
   outro aparelho.
3. Reinstalar o addon: Stremio, Addons, Instalar,
   `https://torrentio.strem.fun/manifest.json`.
4. Validar com um episodio: a lista precisa mostrar fontes com seeders.

## Armadilhas

- O `adb shell input tap` do Mi Box usa as coordenadas do `uiautomator dump`, que
  nao batem com o `screencap`. Pegue os `bounds` do dump.
- `settings put global private_dns_mode on` volta `null` e derruba o adbd por
  alguns segundos.
- Um IP estatico dentro da faixa do pool so e seguro depois da reserva no DHCP.
