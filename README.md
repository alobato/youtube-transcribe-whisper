# youtube-transcribe-whisper

Script para **transcrever vídeos do YouTube** baixando o áudio e rodando transcrição com **Whisper** (MLX). Diferente de usar legendas prontas do YouTube, aqui o áudio é extraído e transcrito localmente com o modelo que você escolher.

## Requisitos

- **macOS** (recomendado para MLX) ou Linux
- **yt-dlp** – download de vídeos/áudio do YouTube
- **ffmpeg** – conversão de áudio para WAV
- **mlx-whisper** – transcrição com Whisper na Apple Silicon (MLX)

## Instalação

### 1. yt-dlp e ffmpeg

```bash
brew install yt-dlp ffmpeg
```

### 2. mlx-whisper (via pipx)

O [mlx-whisper](https://github.com/ml-explore/mlx-examples/tree/main/whisper) roda de forma eficiente em Mac com Apple Silicon. Use `pipx` para instalar o comando global `mlx_whisper`:

```bash
brew install pipx
pipx ensurepath   # opcional: adiciona pipx ao PATH se ainda não estiver
pipx install mlx-whisper
```

Feche e reabra o terminal (ou rode `source` no seu `~/.zshrc` / `~/.bashrc`) e confira:

```bash
mlx_whisper --help
```

### 3. Script

Torne o script executável (se ainda não estiver):

```bash
chmod +x youtube-transcribe-whisper.sh
```

## Uso

```bash
./youtube-transcribe-whisper.sh <url_ou_id> [modelo] [--keep-audio] [--stdout]
```

| Argumento     | Obrigatório | Descrição |
|---------------|-------------|-----------|
| `url_ou_id`   | Sim         | URL do vídeo ou só o ID (ex.: `7Yzkrwd2t-g`) |
| `modelo`      | Não         | Modelo Whisper (padrão: `mlx-community/whisper-turbo`) |
| `--keep-audio`| Não         | Não apaga o arquivo `.wav` após transcrever |
| `--stdout`    | Não         | Envia **apenas** a transcrição para a saída padrão (stdout). Mensagens de progresso vão para stderr |

### Exemplos

Transcrever com modelo padrão (whisper-turbo); a transcrição fica no arquivo `yt_audio_<PID>.txt`:

```bash
./youtube-transcribe-whisper.sh "https://www.youtube.com/watch?v=7Yzkrwd2t-g"
```

Transcrever e **imprimir a transcrição no terminal** (stdout), ideal para redirecionar ou pipe:

```bash
./youtube-transcribe-whisper.sh 7Yzkrwd2t-g --stdout
./youtube-transcribe-whisper.sh 7Yzkrwd2t-g --stdout > transcript.txt
```

Usar outro modelo e manter o áudio:

```bash
./youtube-transcribe-whisper.sh 7Yzkrwd2t-g mlx-community/whisper-large-v3 --keep-audio
```

### Modelos sugeridos

- **mlx-community/whisper-turbo** (padrão) – rápido, bom para uso geral
- **mlx-community/whisper-large-v3** – mais preciso, mais lento
- **mlx-community/whisper-medium** – meio termo entre velocidade e qualidade

A lista completa de modelos compatíveis está no [Hugging Face](https://huggingface.co/mlx-community) (procure por `whisper-*`).

## Saída

- **Sem `--stdout`**: o script deixa um arquivo `yt_audio_<PID>.txt` no diretório atual com a transcrição. O áudio `yt_audio_<PID>.wav` é apagado ao final, a menos que você use `--keep-audio`.
- **Com `--stdout`**: a transcrição é impressa na saída padrão; o `.txt` é removido ao final. Progresso (URL, modelo, “Baixando…”, “Transcrevendo…”) continua em stderr, para não misturar com o texto da transcrição.

## Licença

Uso livre; yt-dlp, ffmpeg e mlx-whisper têm suas próprias licenças.
