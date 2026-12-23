# CarLog

O **diário do seu carro**, em Flutter. Tela principal com atalhos para registrar e consultar tudo do veículo — rápido, num toque.

**Versão atual:** `v0.54.0` — layout novo (Grade e Atenção), Combustível numa tela só, custo do carro, Desfazer e duas cores: Colheita e Mata (ver [`ATUALIZACOES.md`](ATUALIZACOES.md)).

**O que faz:** ⛽ Abastecimento · 📈 Consumo/Média (km/L por trecho, média por mês) · 🔧 Revisões (Programar + histórico buscável, "Ler foto" do orçamento) ·
💲 Minha FIPE · 🛞 Calibragem · 🗓️ Lembretes (IPVA/seguro/…) · até 3 veículos · backup em arquivo · login Google com sincronização (opcional) · temas e idiomas pt/en/es.

## Baixar o app (Android)
Link fixo — sempre a versão mais nova (repositório público, abre sem login):
`https://github.com/viniciostristao1/carlog_app/releases/latest/download/carlog.apk`

## Para desenvolver / contribuir (inclusive IA)
- Flutter 3.44.7 em `/root/flutter`. Código em `app/`.
- **Comece pelo [`AGENTS.md`](AGENTS.md)** (regras, fluxo com a DeepSeek, release e estado atual) e leia [`ARQUITETURA.md`](ARQUITETURA.md) (padrões: store, tela, sync).
- Conferir: `cd app && flutter analyze lib/` e `flutter test -j 1` — ver [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md) (limites da VPS).
- Outros docs: [`APRENDIZADOS.md`](APRENDIZADOS.md) (técnico/gotchas), [`ATUALIZACOES.md`](ATUALIZACOES.md) (changelog), [`IDEIAS.md`](IDEIAS.md), [`FIREBASE.md`](FIREBASE.md),
  [`OCR.md`](OCR.md), [`LANCAMENTO.md`](LANCAMENTO.md) (Play Store).

Build de release sai na nuvem (GitHub Actions) — a VPS não compila Android.
