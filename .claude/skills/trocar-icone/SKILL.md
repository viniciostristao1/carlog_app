---
name: trocar-icone
description: Troca o ícone do launcher e/ou o logo interno do CarLog a partir de uma arte nova do usuário — tools/gerar_icone.py (autocrop + quadrado), flutter_launcher_icons e store/icon_512.png da Play Store. Usar quando o usuário mandar uma imagem para virar ícone ou logo do app. Não usar para publicar a versão (skill publicar-carlog) nem para trocar screenshots/gráfico de recurso da loja (arquivos em store/, sem script).
---

# Trocar ícone / logo — CarLog

Fonte da verdade: `tools/gerar_icone.py` (cabeçalho com o uso) e `APRENDIZADOS.md` (entradas v0.43.0 e v0.46.0). Python do projeto: `tools_venv/bin/python` (Pillow; **não** instalar no venv de outro projeto).

## Portão
- A arte nova fica na **raiz do repositório** (o script roda de lá e as artes antigas ficam citadas nos docs: **não apagar nem mover** as antigas). Repositório PÚBLICO: confirme que a imagem pode ser publicada.
- Mexe em `app/assets/icon/` e nos mipmaps Android → é mudança de `app/**`: o push dispara o CI. Vira versão pela skill `publicar-carlog` ou fica em commit local, dito ao usuário.
- **Nunca** `flutter build` local.

## Passos
1. `free -h` (ver `PROTOCOLO_VPS.md`). `cd /root/carlog_app`.
2. Gerar: `tools_venv/bin/python tools/gerar_icone.py <arte_icone.png> [<arte_logo.png>]` (sem argumentos usa os padrões `ORIGEM`/`LOGO_ORIGEM` do script; atualize o padrão e o comentário se a nova arte virar a oficial).
   Produz `app/assets/icon/carlog_icon.png` (1024), `carlog_fg.png` (1024, adaptive) e `carlog_logo.png` (256, logo do AppBar).
3. Se **o ícone do launcher** mudou: `cd app && /root/flutter/bin/dart run flutter_launcher_icons` (um comando por vez). Se só o logo interno mudou e `carlog_icon.png`/`carlog_fg.png` saíram idênticos, não precisa (conferir com `git status`).
4. Play Store: regerar `store/icon_512.png` do `carlog_icon.png` (Pillow, LANCZOS, 512).
5. Atualizar o comentário do `app/pubspec.yaml` (seção `flutter_launcher_icons`) com a arte usada e registrar em `APRENDIZADOS.md`.
6. Conferir a imagem de verdade: abrir `app/assets/icon/carlog_icon.png` com a ferramenta de leitura de imagens; o desenho deve estar grande, sem margem preta sobrando.

## Conferência
`git status --short` mostra só `app/assets/icon/`, os mipmaps `app/android/**/mipmap*`, `store/icon_512.png`, `tools/gerar_icone.py`, `app/pubspec.yaml` (comentário) e docs. Analyze limpo.

## Entrega
Dizer qual arte foi usada, quais arquivos mudaram e se ficou em commit local ou virou versão. Mostrar o ícone ao usuário.

## Nunca
- Apagar/mover as artes antigas da raiz; mudar `adaptive_icon_background` sem mostrar o resultado; alterar `applicationId` ou nome de exibição.
- Rodar `flutter_launcher_icons` junto com outro comando pesado (VPS).
