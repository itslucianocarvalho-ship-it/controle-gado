# Controle de Gado

App de controle reprodutivo do rebanho (inseminação, parto, desmama), feito para usar no celular e no computador.

- Abre e funciona sem internet (PWA: dá para instalar pelo navegador).
- Sincroniza entre aparelhos pelo Supabase quando há internet, usando um "código da fazenda".
- Os dados do rebanho não ficam neste repositório: são importados no app (aba Dados) a partir de um arquivo de backup.

## Arquivos
- `index.html`: o app inteiro.
- `sw.js`: faz o app abrir sem internet.
- `manifest.json`, `icon.svg`: instalação na tela inicial.
- `supabase.sql`: rodar uma vez no SQL Editor do Supabase para criar a tabela e as funções de sincronização.
