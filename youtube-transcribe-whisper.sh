#!/usr/bin/env bash

# Transcreve vídeos do YouTube baixando o áudio e rodando Whisper (mlx_whisper).
# Uso: youtube-transcribe-whisper.sh <url_ou_id> [modelo] [--keep-audio] [--stdout]
# Exemplo: youtube-transcribe-whisper.sh "https://www.youtube.com/watch?v=7Yzkrwd2t-g"
# Exemplo: youtube-transcribe-whisper.sh 7Yzkrwd2t-g mlx-community/whisper-turbo --stdout

set -e

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <url_or_id> [model] [--keep-audio] [--stdout]"
  echo ""
  echo "  url_or_id   URL completa ou ID do vídeo do YouTube"
  echo "  model       Modelo Whisper (opcional, default: mlx-community/whisper-turbo)"
  echo "  --keep-audio  Não apagar o arquivo de áudio após transcrever"
  echo "  --stdout      Enviar apenas a transcrição para stdout (mensagens de progresso vão para stderr)"
  echo ""
  echo "Exemplos:"
  echo "  $0 \"https://www.youtube.com/watch?v=7Yzkrwd2t-g\""
  echo "  $0 7Yzkrwd2t-g mlx-community/whisper-turbo --stdout"
  echo "  $0 7Yzkrwd2t-g mlx-community/whisper-turbo --keep-audio"
  exit 1
fi

INPUT="$1"
KEEP_AUDIO=0
STDOUT=0
MODEL="mlx-community/whisper-turbo"

# Parâmetros opcionais
shift || true
while [[ $# -gt 0 ]]; do
  case "$1" in
    --keep-audio)
      KEEP_AUDIO=1
      shift
      ;;
    --stdout)
      STDOUT=1
      shift
      ;;
    *)
      MODEL="$1"
      shift
      ;;
  esac
done

# Normalizar para URL se for só o ID
if [[ ! "$INPUT" =~ ^https?:// ]]; then
  URL="https://www.youtube.com/watch?v=${INPUT}"
else
  URL="$INPUT"
fi

# Nome do arquivo de áudio: template com %(ext)s para o yt-dlp preencher com "wav"
# mlx_whisper gera transcript com mesmo nome base e extensão .txt
AUDIO_FILE="yt_audio_$$.%(ext)s"
AUDIO_FILE_FINAL="yt_audio_$$.wav"
TRANSCRIPT_FILE="yt_audio_$$.txt"
trap '[[ "$KEEP_AUDIO" -eq 0 ]] && rm -f "$AUDIO_FILE_FINAL"; [[ "$STDOUT" -eq 1 ]] && rm -f "$TRANSCRIPT_FILE"' EXIT

echo "URL: $URL" >&2
echo "Modelo: $MODEL" >&2
echo "Baixando áudio..." >&2

yt-dlp -x --audio-format wav -o "$AUDIO_FILE" "$URL"

if [[ ! -f "$AUDIO_FILE_FINAL" ]]; then
  echo "Erro: arquivo de áudio não encontrado ($AUDIO_FILE_FINAL)." >&2
  exit 1
fi

echo "Transcrevendo com Whisper..." >&2
mlx_whisper --verbose False --model "$MODEL" "$AUDIO_FILE_FINAL"

if [[ "$STDOUT" -eq 1 ]]; then
  [[ -f "$TRANSCRIPT_FILE" ]] && cat "$TRANSCRIPT_FILE"
fi
