<div align="center">

# macOS Quick Actions

**Быстрые действия Finder: сжать фото и видео, поставить водяной знак, распознать PDF и аудио в текст. Правый клик по файлу, и готово.**<br>
**Finder Quick Actions: compress photos and videos, add a watermark, turn PDFs and audio into text. Right-click a file and you're done.**

![macOS](https://img.shields.io/badge/macOS-Automator-black?logo=apple)
![Homebrew](https://img.shields.io/badge/deps-Homebrew-orange?logo=homebrew)
![Offline](https://img.shields.io/badge/network-none-green)
![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey)

[Русский](#русский) · [English](#english)

</div>

---

## Русский

Пять действий Automator для меню Finder «Быстрые действия» (правый клик → «Быстрые действия» или «Службы»). Можно выделить сразу несколько файлов. Всё работает локально, исходные файлы не меняются: результат кладётся рядом.

| Действие | Что делает | Результат | Нужно |
|---|---|---|---|
| **Compress Photo** | Уменьшает картинку до 750 px по длинной стороне (меньше не увеличивает) и сжимает в WebP, качество 78, без метаданных | `имя.webp` | `cwebp` |
| **Watermark Photo** | Уменьшает до 1080 px, ставит водяной знак в правый нижний угол (30 % ширины, прозрачность 40 %) и сжимает в WebP 88 с чёткими шрифтами (`-sharp_yuv`) | `имя.webp` | `magick`, `cwebp`, файл `~/Documents/watermark.png` |
| **Compress Video** | H.264 (crf 28, preset fast) + AAC 128 кбит/с | `имя.mov_compressed.mp4` | `ffmpeg` |
| **PDF to Text** | Распознаёт все страницы PDF (до 100) на русском и английском и собирает в один файл | `имя_FULL_ocr.txt` | `magick`, `tesseract` с языком `rus` |
| **Audio to Text** | Расшифровывает аудио через Whisper на русском: быстро и точно через [`reels2text`](https://github.com/zhekasystema/reels2text) (`mlx-whisper` + `turbo`, если установлен), иначе обычный `whisper` (`tiny`) | `имя.txt` | `whisper`; для быстрого режима — папка `~/reels2text` ([инструкция](https://github.com/zhekasystema/reels2text)) |

### Установка

1. Поставьте нужные программы через [Homebrew](https://brew.sh):
   ```bash
   brew install webp imagemagick ffmpeg tesseract tesseract-lang openai-whisper
   ```
2. Скачайте репозиторий и дважды щёлкните нужный файл `.workflow` в папке [`workflows/`](workflows). macOS предложит установить быстрое действие. Можно и вручную скопировать файлы в `~/Library/Services/`.
3. Для **Watermark Photo** положите свой водяной знак в `~/Documents/watermark.png` (PNG с прозрачностью).
4. Правый клик по файлу в Finder → «Быстрые действия». Если пункта нет: «Системные настройки → Основные → Расширения (Расширения входа) → Finder» или «Клавиатура → Сочетания клавиш → Службы», включите действие.

### Настройка

Откройте `.workflow` в Automator и поменяйте значения в начале скрипта: максимальный размер (`750`, `maxDimension`), качество WebP, размер и прозрачность водяного знака, модель Whisper (`tiny`, `base`, `small`, `medium`, `large`), папку `reels2text` с быстрой моделью. Тексты скриптов для чтения лежат в [`scripts/`](scripts).

### Важно

- Пути к программам указаны для Homebrew на Apple Silicon (`/opt/homebrew/bin`). На Mac с Intel замените их на `/usr/local/bin`.
- **Compress Photo** и **Watermark Photo** сохраняют результат как `имя.webp` и перезаписывают файл с таким именем, если он уже есть.
- **PDF to Text** перебирает до 100 страниц: длинные документы обрезаются, а короткие обрабатываются чуть дольше.
- При первом запуске **Audio to Text** Whisper скачивает модель (`tiny` — около 75 МБ). Дальше всё работает без интернета.

### Лицензия

[MIT](LICENSE) © 2026 Евгений Федь

---

## English

Five Automator workflows for Finder's Quick Actions menu (right-click → Quick Actions or Services). Multiple files can be selected at once. Everything runs locally; originals are untouched and results are saved next to them.

| Action | What it does | Output | Needs |
|---|---|---|---|
| **Compress Photo** | Downscales to 750 px on the long side (never upscales), WebP quality 78, strips metadata | `name.webp` | `cwebp` |
| **Watermark Photo** | Downscales to 1080 px, adds a watermark in the bottom-right corner (30% width, 40% opacity), WebP 88 with `-sharp_yuv` | `name.webp` | `magick`, `cwebp`, `~/Documents/watermark.png` |
| **Compress Video** | H.264 (crf 28, preset fast) + AAC 128 kbps | `name.mov_compressed.mp4` | `ffmpeg` |
| **PDF to Text** | OCR of all PDF pages (up to 100), Russian + English, into one file | `name_FULL_ocr.txt` | `magick`, `tesseract` with `rus` |
| **Audio to Text** | Whisper transcription, Russian: fast and accurate via [`reels2text`](https://github.com/zhekasystema/reels2text) (`mlx-whisper` + `turbo`, if installed), otherwise plain `whisper` (`tiny`) | `name.txt` | `whisper`; for the fast mode, a `~/reels2text` folder ([setup](https://github.com/zhekasystema/reels2text)) |

### Installation

1. Install dependencies with Homebrew: `brew install webp imagemagick ffmpeg tesseract tesseract-lang openai-whisper`.
2. Double-click a `.workflow` file from [`workflows/`](workflows) to install it, or copy it to `~/Library/Services/`.
3. For Watermark Photo, put your transparent PNG at `~/Documents/watermark.png`.
4. Right-click a file in Finder → Quick Actions. Enable the action in System Settings if it does not appear.

Tool paths assume Homebrew on Apple Silicon (`/opt/homebrew/bin`); on Intel Macs change them to `/usr/local/bin`. Settings (sizes, quality, watermark, Whisper model, language and the `reels2text` folder) are at the top of each script; readable copies are in [`scripts/`](scripts). Notifications are in Russian.

### License

[MIT](LICENSE) © 2026 Евгений Федь
