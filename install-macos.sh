#!/bin/bash
# Установка Obsidian и конспектов МГТУ им. Носова (macOS)
# Запуск: curl -fsSL https://raw.githubusercontent.com/OstapRedneb/MGTU_Nosov_notes/RELEASE/install-macos.sh | bash

REPO_URL="https://github.com/OstapRedneb/MGTU_Nosov_notes.git"
TARGET="$HOME/Documents/MGTU_Nosov_notes"
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

echo "=================================================="
echo "   Установка Obsidian и конспектов МГТУ им. Носова"
echo "=================================================="
echo

# ---------------- 1. Git ----------------
if ! xcode-select -p >/dev/null 2>&1 && [ ! -x /opt/homebrew/bin/git ] && [ ! -x /usr/local/bin/git ]; then
  echo "[1/3] Нужен Git. Появится окно «Установить инструменты разработчика» — нажмите «Установить»."
  echo "      Это займёт несколько минут, скрипт подождёт."
  xcode-select --install >/dev/null 2>&1 || true
  until xcode-select -p >/dev/null 2>&1; do sleep 5; done
fi
echo "[1/3] Git: OK"

# ---------------- 2. Obsidian ----------------
if [ ! -d "/Applications/Obsidian.app" ] && [ ! -d "$HOME/Applications/Obsidian.app" ]; then
  echo "[2/3] Obsidian не найден, устанавливаю..."
  if command -v brew >/dev/null 2>&1 && brew install --cask obsidian; then
    :
  else
    echo "      Сейчас откроется сайт: скачайте Obsidian, откройте .dmg"
    echo "      и перетащите Obsidian в папку «Программы»."
    open "https://obsidian.md/download"
    read -r -p "      Когда закончите, нажмите Enter... " < /dev/tty
  fi
fi
echo "[2/3] Obsidian: OK"

# ---------------- 3. Конспекты ----------------
if [ -d "$TARGET/.git" ]; then
  echo "[3/3] Конспекты уже скачаны, обновляю..."
  git -C "$TARGET" pull --ff-only || echo "      Обновить не получилось (видимо, есть ваши правки). Ничего страшного."
elif [ -e "$TARGET" ]; then
  echo "Папка $TARGET уже существует, но это не копия репозитория."
  echo "Переименуйте или удалите её и запустите команду ещё раз."
  exit 1
else
  echo "[3/3] Скачиваю конспекты в $TARGET"
  if ! git clone "$REPO_URL" "$TARGET"; then
    echo "Не удалось скачать конспекты. Проверьте интернет и попробуйте ещё раз."
    exit 1
  fi
fi

# Без имени и почты Git не даст сохранять изменения из Obsidian
git config --global user.name  >/dev/null 2>&1 || git -C "$TARGET" config user.name  "$(id -un)"
git config --global user.email >/dev/null 2>&1 || git -C "$TARGET" config user.email "$(id -un)@users.noreply.github.com"

printf '%s' "$TARGET" | pbcopy

cat <<EOF

==================================================
  Готово! Конспекты лежат здесь:
  $TARGET
==================================================

Что сделать в Obsidian:
  1. Нажмите «Открыть папку как хранилище» / Open folder as vault.
  2. Выберите папку Документы → MGTU_Nosov_notes
     (или нажмите ⌘⇧G, ⌘V и Enter — путь уже в буфере обмена).
  3. На вопрос про плагины нажмите «Доверять автору и включить плагины».

Новые конспекты: в Obsidian ⌘P → наберите pull → «Git: Pull».
EOF

open -a Obsidian 2>/dev/null || true
