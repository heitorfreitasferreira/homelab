---
name: xbox360
description: Xbox 360 Slim RGH Corona 4GB. Jogos GOD, iso2god, pendrive FAT32, FTP, XeLL e PicoFlasher.
---

# Xbox 360 Slim RGH

Console do Heitor. O handoff completo fica em `~/xbox360-backup/XBOX360.md`: leia
inteiro antes de agir. A pasta de trabalho e `~/x360-work/`.

## Console

- Xbox 360 Slim, modelo 1439, fabricado em 2012-10-25.
- Placa Corona 4GB: eMMC de 4 GB, sem HD interno. Imagem de NAND de 48 MB.
  Confirmada pelo NAND Flasher, que detecta MMC NAND device e Corona v2/v4/v6.
- Kinect presente. Ethernet e Wi-Fi no proprio console.

## RGH e dashboards

- Desbloqueio RGH, nao LT. Confirmado porque o DashLaunch leu `launch.ini` de um
  pendrive e abriu o Aurora.
- Dashboard original 2.0.16203.0. DashLaunch 3.07 (510). Aurora 0.7b2 e o padrao,
  em `Usb:\apps\aurora-v0.7b2\Aurora.xex`.
- XeXMenu 1.1 como resgate em
  `Content/0000000000000000/C0DE9999/00080000/C0DE99990F586558`. Mostrar "No
  games discovered" com jogos em GOD e normal.
- `launch.ini` do pendrive de boot: `Default = Usb:\apps\aurora-v0.7b2\Aurora.xex`,
  `liveblock = true`, `noupdater = true`.
- Sem o pendrive de boot o console cai na dashboard original.
- Jogos de 2015 em diante podem exigir dashboard 16537 ou mais novo. Atualizar
  para 17559 exige leitor de eMMC por hardware, imagem no xeBuild com patch
  `noinitmu` e flash pelo `rawflash4g`. Sem o leitor nao ha recuperacao.

## Backup de NAND e CPU key

- Dois dumps de leituras separadas em `~/xbox360-backup/`, 48 MB cada, identicos
  byte a byte. `cpukey.txt` na mesma pasta, e o XeLL mostra a mesma key.
- Copias no pendrive de boot, em
  `apps/simple-360-nand-flasher-v1.5b-read-only/`.
- A eMMC nao mostrou erro nos dois dumps. Continua sendo a peca fragil do modelo.

## Pendrive FAT32, parametros exatos

O console recusa o FAT32 que o `mkfs.vfat` cria por padrao em pendrive grande.
Formato: MBR (`dos`) com particao tipo `0x0b` (FAT32 CHS). O tipo `0x0c` (FAT32
LBA) nao foi montado pelo console.

```sh
sudo sfdisk /dev/sda <<'SD'
label: dos
start=2048, type=0b
SD
sudo mkfs.vfat -F 32 -s 64 -n GAMES /dev/sda1
```

`-s 64` e cluster de 32 KB em setor de 512 B. Via udisks sem sudo, use
`gdbus call` com `org.freedesktop.UDisks2.Block.Format dos` e
`PartitionTable.CreatePartitionAndFormat 0 0 "0x0b" "" "{}" vfat`.

Regras: MBR, nao GPT. Particao unica, primeira do disco. Cluster de 32 KB no
maximo. Nunca formatar pelo console, que cria FATX ilegivel no Arch. exFAT o
console nao le. Conferir antes de copiar:
`lsblk -o NAME,SIZE,PTTYPE,PARTTYPE,FSTYPE,LABEL /dev/sda`.

## ISO para GOD com iso2god

```sh
iso2god -j 4 "jogo.iso" ~/x360-work/god
iso2god -j 4 --trim=none "jogo.iso" ~/x360-work/god   # se o jogo reclamar do trim
```

- Binario em `/usr/bin/iso2god`, pacote `iso2god-rs` (AUR). O `iso2god-next`
  e GUI GTK4 que envia direto por FTP ao Aurora.
- GOD fatia o jogo em partes de ~1 GB, o que nunca encosta no limite de 4 GB do
  FAT32.

## Copia para o pendrive, validada

```sh
set -e
M=/run/media/$USER/GAMES
cp -r ~/x360-work/god/. "$M/Content/0000000000000000/"
sync
diff -rq ~/x360-work/god "$M/Content/0000000000000000" && echo IDENTICO
find "$M/Content" -type f -size +4G        # tem que sair vazio
udisksctl unmount -b /dev/sda1 && udisksctl power-off -b /dev/sda
```

Quando a copia roda em segundo plano, o watcher fecha o ciclo sozinho: espere o
`cp` terminar, renomeie a pasta `.tmp`, `sync`, `diff -rq` e so ejete com o diff
limpo. `udisksctl power-off` evita o sistema marcado como sujo. Velocidade
medida: ~2,7 MB/s em USB 2.0 com arquivos pequenos. 12 GB levam ~40 min.

## No console

- Aurora: Start abre settings, Back abre a aba System com File Manager, B
  filtra, Y mostra detalhes, X navega.
- Adicionar jogo GOD: Start > Settings > Content > Manage Paths > adicionar
  `Usb:\Content\0000000000000000` com profundidade 3 > Scan Now.
- Controle de Xbox Series nao funciona no 360. `UsbdSecPatch` como plugin do
  DashLaunch libera controle XInput sem chip de autenticacao. Sem fio exige
  adaptador Mayflash Magic-X.

## FTP na LAN

- `ftpdll` mantem servidor FTP na porta 7564, usuario e senha xbox/xbox, modo
  ativo. O DashLaunch 3.07 tambem tem FTP embutido.
- Serve para arrastar GOD direto para `Usb0:\Content\0000000000000000`, sem
  pendrive e sem re-scan manual.
- Vazao real: 0,4 a 10 MB/s no Aurora com FileZilla. Pendrive USB 2 ainda ganha.
- Rede do console: cabo no switch e WAN bloqueada por MAC no roteador.
- A LAN libera alem do FTP: DLNA com 360 Media Server, NetISO/ConnectX rodando
  ISO direto do PC, caminho SMB como scan path do Aurora e a interface web do
  XeLL. Capas, sinopse e Homebrew Store exigem internet de verdade: nao conectar.

## XeLL

- Liga com o botao de ejetar. Mostra a CPU key na tela.
- Com cabo de rede pega IP por DHCP. Sem roteador, usa 192.168.1.99. Abrir esse
  IP no navegador mostra a pagina do XeLL Reloaded, com CPU key, DVD key, raw
  flash, keyvault, fuses, log de boot, shutdown e reboot.
- Desconectar adaptador USB de Wi-Fi antes, senao o boot trava.
- XeLL padrao ignora `updflash.bin` em console MMC. Flash de NAND em Corona 4GB
  e por `rawflash4g` ou por hardware.

## PicoFlasher com firmware hax360

Leitor de eMMC barato para Corona 4GB. Nao precisa de xFlasher360.

- Firmware: fork do hax360 (kmx360), requer PicoFlasher V4 ou mais novo.
  Gravacao e operacao pelo J-Runner with Extras, no Windows.
- Pads no console: J2C1 e J2C3, os mesmos de Corona, Waitsburg e Stingray. Sao
  6 fios mais GND, soldados na placa. E a parte onde da errado.
- Pinout SPI: Pico GP16=SPI_MISO, GP17=SPI_SS_N, GP18=SPI_CLK, GP19=SPI_MOSI,
  GP20=SMC_DBG_EN, GP21=SMC_RST_XDK_N, GND.
- Leitura: fonte plugada, console desligado. J-Runner > Read NAND. Ele le duas
  vezes e compara sozinho. Guardar os dumps fora do notebook.
- Nunca escrever na NAND sem leitura verificada antes. O Pico clone custa 30 a
  50 reais, o custo real e a solda.

## Regras que nao se quebram

1. Nunca aceitar update oficial, por pendrive, disco, Kinect ou internet. Em
   RGH isso grava bootloader de fabrica e brick.
2. Nunca conectar na Xbox Live.
3. Nada de jogo, rip ou save na memoria interna. A eMMC e o componente que
   falha nesse modelo. Nunca formatar o Memory Unit.
4. Atualizar dashboard so com leitor de eMMC por hardware, imagem com patch
   `noinitmu` no xeBuild e flash pelo `rawflash4g`.
5. Nao executar XEX de fonte duvidosa. Em RGH qualquer XEX roda com privilegio
   de kernel.

## Jogos e estado dos pendrives

- `~/x360-work/god/415608C3/` = Call of Duty Black Ops II, 8,18 GB.
- `~/x360-work/god/415607F7/` = Guitar Hero III, 3,75 GB. Total 12 GB.
- Pendrive de boot, 4 GB, rotulo XBOX, FAT32 e MBR: apps do Aurora, NAND
  flasher, XeLL, hdd-compat, hacked-bc e o XeXMenu, com `launch.ini`.
- Pendrive de jogos, 29 GB, rotulo GAMES: primeiro formato em `0x0c` nao montou,
  reformatado em `0x0b`. Antes de confiar, conferir se a pasta `.tmp` virou
  `0000000000000000`, rodar o `diff -rq` e so entao ejeta.
