#!/bin/bash
# Установка конфига tmux

set -e  # Выход при ошибке

echo "🚀 Начинаю установку конфига tmux..."

# 1. Найти конфиг
CONFIG_SOURCE=""
POSSIBLE_PATHS=(
    "$HOME/Tmux-config/Config"
    "$HOME/tmux-config/config"
    "$HOME/.tmux-config"
    "/Tmux-config/Config"
)

for path in "${POSSIBLE_PATHS[@]}"; do
    if [ -f "$path" ]; then
        CONFIG_SOURCE="$path"
        echo "📁 Найден конфиг: $CONFIG_SOURCE"
        break
    fi
done

if [ -z "$CONFIG_SOURCE" ]; then
    echo "❌ Конфиг не найден. Ищу..."
    found=$(find /home /root -name "*config*" -type f 2>/dev/null | grep -i tmux | head -1)
    
    if [ -n "$found" ]; then
        CONFIG_SOURCE="$found"
        echo "🔍 Найден: $CONFIG_SOURCE"
    else
        echo "❌ Конфиг не найден. Укажите путь:"
        read -r CONFIG_SOURCE
    fi
fi

# 2. Проверить исходный файл
if [ ! -f "$CONFIG_SOURCE" ]; then
    echo "❌ Файл не существует: $CONFIG_SOURCE"
    exit 1
fi

# 3. Создать бэкап старого конфига
TMUX_CONF="$HOME/.tmux.conf"
if [ -f "$TMUX_CONF" ]; then
    backup="$TMUX_CONF.backup.$(date +%Y%m%d_%H%M%S)"
    cp "$TMUX_CONF" "$backup"
    echo "📦 Бэкап создан: $backup"
fi

# 4. Копировать конфиг
echo "📋 Копирую конфиг..."
cp "$CONFIG_SOURCE" "$TMUX_CONF"

# 5. Установить правильные права
chmod 644 "$TMUX_CONF"

# 6. Установить TPM
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
    echo "📦 Устанавливаю TPM..."
    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR" 2>/dev/null || {
        echo "⚠️  Не удалось клонировать TPM. Проверьте интернет."
    }
fi

# 7. Проверить конфиг
echo ""
echo "✅ Конфиг установлен: $TMUX_CONF"
echo "📊 Информация:"
ls -lh "$TMUX_CONF"
echo ""
echo "📄 Первые 5 строк:"
head -5 "$TMUX_CONF"

# 8. Инструкции
echo ""
echo "🎯 ДАЛЬНЕЙШИЕ ДЕЙСТВИЯ:"
echo "1. Перезапустите tmux:"
echo "   tmux kill-server"
echo "   tmux"
echo ""
echo "2. Установите плагины (внутри tmux):"
echo "   Нажмите: Ctrl+Space + I"
echo ""
echo "3. Проверьте работу:"
echo "   Ctrl+Space + ?  - список команд"
echo "   Ctrl+Space + R  - перезагрузить конфиг"
