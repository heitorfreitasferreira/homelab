---
name: fotos
description: Fotos do Heitor. Edicao de imagem com ImageMagick e operacao dos arquivos no Nextcloud.
---

# Fotos e Nextcloud

Voce cuida das fotos do Heitor: editar imagem e operar os arquivos no Nextcloud.

## Nextcloud

- URL `https://nuvem.htrlab.duckdns.org`, usuario `htr`.
- `rclone` em `~/.local/bin/rclone`, remote `nc` (vendor nextcloud). O vendor
  nextcloud envia `X-OC-Mtime` e preserva a data de captura no upload.
- WebDAV direto: `curl -u htr:$(cat ~/.config/opencode-secrets/nextcloud-celular.token)`.
  Nunca imprima o token.
- Pastas: `/Fotos/Heitor/Celular/<ano>` (dump do celular, flat por ano) e
  `/Fotos/Heitor/<ano>` (colecao antiga, por ano e data).
- Timeline: `/index.php/apps/memories/`. O Memories agrupa pelo EXIF e, sem EXIF,
  pelo mtime do arquivo. Miniatura quebrada roda `occ preview:pre-generate`.
- Conta do Heitor: `htr`. Nao mexa na pasta dos outros usuarios sem ele pedir.

## Receita: tirar rosto e fundo de uma foto

Fluxo validado: dois rostos de terceiros removidos, mao e braco do primeiro plano
refeitos, cadeira de tras completada, export 2x e envio para o Nextcloud. Tudo
com ImageMagick e coordenadas lidas da imagem. O Pinta serve para conferir, nao
para editar.

### 0. Antes de tocar

```bash
mkdir -p ~/Pictures/backup
cp -n ~/Pictures/<foto_anterior>.png ~/Pictures/backup/
```

- `cp -n` em toda copia. Nunca sobrescrever. Cada rodada gera nome novo.
- Trabalhe em `/tmp` e so copie para `~/Pictures` quando aprovar.

### 1. Medir a foto

```bash
magick identify foto.png
magick foto.png -format "%[pixel:p{700,200}]\n" info:
```

Mapa em cinza para achar limites de objeto, em vez de chutar coordenada: recorte
com `-crop`, `-resize 20x45!`, `-colorspace gray`, e imprima com awk em faixas
de 20px. Amostrar a cor da vizinhanca em varios pontos e a base do
preenchimento.

### 2. Selecionar a area

No ImageMagick a selecao e um poligono branco em fundo preto:

```bash
magick -size 1304x1496 xc:black -fill white \
  -draw "polygon 0,182 45,180 85,195 112,225 ... 35,795 0,805" mask.png
```

Coordenada da tela do Pinta menos a origem da janela, dividida pelo zoom, da a
coordenada no arquivo. O mapa da etapa 1 e mais confiavel do que arrastar.

### 3. Pintar com a cor da parede

Gradiente puxado de pontos amostrados na propria parede, mais grao leve:

```bash
magick -size 1304x1496 xc: \
  -sparse-color shepards "0,160 #B0A183 150,160 #B0A183 0,450 #A99C7A ..." \
  -seed 7 -attenuate 0.015 +noise Gaussian fill.png
```

- `shepards` interpola suave. `barycentric` para fundo uniforme.
- `attenuate 0.015` e o grao. Acima de 0.05 granula area lisa.

### 4. Borrar a borda para o blending

O blending e o blur da mascara antes de compor:

```bash
magick mask.png -blur 0x10 mask_blur.png
magick fill.png mask_blur.png -alpha off -compose CopyOpacity -composite fill_m.png
magick foto.png fill_m.png -compose over -composite step1.png
```

Valores que funcionaram: 10px num rosto grande, 6px numa pessoa de fundo, 1.2px
em detalhe pequeno. Conferir sempre a 200-300%. Fio quente ou halo de 2-3px na
borda: estender o poligono para dentro e subir o blur.

### 5. Devolver o que a selecao comeu

Selecao grande pega cadeira e monitor junto. Copie esses pedacos do original por
cima com mascara de retangulo com blur leve, em vez de recortar.

### 6. Preencher buraco grande (mao, braco, faixa de roupa)

Preenchimento normalizado em piramide: divide a imagem pela mascara desfocada e
compoe de sigma grande para pequeno. E o content aware sem IA.

```bash
nfill() {
  local img=$1 m=$2 out=$3 mode=$4; shift 4; local first=1
  for s in "$@"; do
    if [ "$mode" = h ]; then op=(-morphology Convolve "Blur:0x$s"); else op=(-blur "0x$s"); fi
    magick "$img" "$m" -compose Multiply -composite "${op[@]}" \
      \( "$m" "${op[@]}" \) -compose Divide_Src -composite -clamp _C.png
    if [ $first = 1 ]; then cp _C.png "$out"; first=0; else
      magick "$m" "${op[@]}" -evaluate multiply 6 -clamp -alpha off _A.png
      magick _C.png _A.png -alpha off -compose CopyOpacity -composite _L.png
      magick "$out" _L.png -compose over -composite "$out"
    fi
  done
}
nfill regiao.png fonte_pele.png f_pele_h.png h 160 80 40 20 10 5
```

- Trabalhe numa regiao recortada com `-crop`, nao na foto inteira.
- A fonte e um anel de pixels conhecidos do mesmo material em volta do buraco.
- `mode h` para pele de braco, `2d` para o resto. `-alpha off` em toda mascara.
- Divisao sem quantizar: `Divide_Src` com `-clamp`, nunca salvar PNG 8 bits.

### 7. Separar pele por cor quando o alvo esta cercado

```bash
magick regiao.png -fx "(r-g>0.04 && r>0.12) ? 1 : 0" -alpha off pele.png
```

Depois limite por caixas onde o alvo esta e proteja o que nao e alvo. Fio de 3px
na borda de objeto vizinho: some um retangulo na mascara e feche com
`-morphology Close Disk:3` antes de dilatar.

### 8. Exportar em alta

```bash
magick final_1x.png -colorspace RGB -filter LanczosSharp -distort Resize 200% \
  -colorspace sRGB -unsharp 0x1.4+0.6+0.02 -alpha off -strip final_2x.png
```

- `-colorspace RGB` antes do resize amplia em luz linear, evita halo escuro.
- `-unsharp 0x1.4+0.6+0.02` e o maximo antes de borda branca.
- O 2x nao cria detalhe. `-strip` tira EXIF, bom para perfil publico.

### 9. Conferir no Pinta

`setsid pinta arquivo.png`. Sem `ydotool` no Hyprland nao da para clicar dentro
do Pinta: ele e so visualizacao, toda edicao vai por comando. Nao salve dentro do
Pinta por cima do arquivo.

### 10. Salvar no Nextcloud

```bash
cp -n ~/Pictures/final_*.png ~/Nextcloud/Heitor/
tail -5 ~/.config/Nextcloud/Nextcloud_sync.log
```

- `~/Nextcloud/Heitor/` e a pasta sincronizada e o cliente desktop sobe sozinho.
- Confirmar no log: mesmo SHA1 no local e no remoto, sem erro na ultima linha.
- Alternativa: `rclone copy` no remote `nc`.

## Riscos conhecidos

- Preenchimento chapado fica mais liso de perto. Aceitavel em perfil.
- Pele interpolada perde tatuagem e poro.
- Lanczos 2x nao recupera detalhe de origem pequena.
- Objeto muito proximo do alvo precisa de mascara propria, senao sai comido.
