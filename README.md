# lives-termux

Scripts para gravar lives no Termux (Android) com Streamlink e ffmpeg.
Sites: Stripchat, Cam4 e Chaturbate.

## Arquivos

- `bin/lives`: grava a live e converte TS para MKV (`-c copy`). Apaga o TS so se a conversao der certo.
- `bin/livesfix`: converte TS que ficaram sem converter.
- `bash_functions/stct.sh`: funcao `stct`, que repete `lives` em loop com espera crescente (backoff).
- `streamlink-plugins/chaturbate.py` e `cam4.py`: plugins portados para o Streamlink 8.x.

## Instalacao

```bash
pkg install streamlink ffmpeg
termux-setup-storage

cp bin/lives bin/livesfix $PREFIX/bin/
chmod +x $PREFIX/bin/lives $PREFIX/bin/livesfix

mkdir -p ~/.config/streamlink/plugins ~/.bash_functions
cp streamlink-plugins/*.py ~/.config/streamlink/plugins/
cp bash_functions/stct.sh ~/.bash_functions/
```

O plugin do Stripchat e comunitario e nao esta neste repositorio. Instale-o a parte na mesma pasta de plugins.

Carregue a funcao no `~/.bashrc`:

```bash
source ~/.bash_functions/stct.sh
```

Nao coloque scripts executaveis em `~/.bash_functions`, pois a pasta e carregada com `source`.

## Uso

```bash
lives https://chaturbate.com/usuario/
lives cb:usuario
lives cam4:usuario
lives usuario            # Stripchat (padrao)
lives sc:usuario [qualidade]
stct cb:usuario          # loop com backoff
livesfix                 # converte TS pendentes em ~/storage/shared/Porno
```

Arquivos salvos em `~/storage/shared/Porno/<Site>/<usuario>/d-AAAAMMDD-HHMMSS.mkv`.

## Observacoes

- Ctrl+C para a gravacao e o script converte para MKV. Um segundo Ctrl+C durante a conversao a interrompe e o TS e mantido.
- Os plugins dependem das APIs dos sites e podem quebrar se elas mudarem.
