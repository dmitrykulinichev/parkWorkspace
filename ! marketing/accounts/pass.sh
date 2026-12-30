#!/bin/bash
# Паролі акаунтів на зовнішніх майданчиках (просування g24) — у Keychain цього Mac, не у файлах і не в чаті.
#   pass.sh new <сайт> [alnum]   — згенерувати надійний пароль, зберегти в Keychain і скопіювати в буфер (Cmd+V);
#                                  alnum — лише латинські літери й цифри (сайти, що не приймають символів)
#   pass.sh renew <сайт> [alnum] — замінити пароль (якщо сайт не прийняв попередній)
#   pass.sh get <сайт>           — скопіювати збережений пароль у буфер
# Запис у Keychain: служба «g24-promo:<сайт>», акаунт — LOGIN нижче. Сам пароль скрипт не друкує.
set -euo pipefail
LOGIN=danutakiev@gmail.com
cmd=${1:-}; site=${2:-}; mode=${3:-}
[ -n "$cmd" ] && [ -n "$site" ] || { echo "Використання: pass.sh new|renew|get <сайт> [alnum]" >&2; exit 1; }
svc="g24-promo:$site"
case "$cmd" in
  renew)
    security delete-generic-password -s "$svc" -a "$LOGIN" >/dev/null 2>&1 || true
    exec "$0" new "$site" "$mode"
    ;;
  new)
    if security find-generic-password -s "$svc" -a "$LOGIN" >/dev/null 2>&1; then
      echo "Для $site пароль уже є — pass.sh get $site" >&2; exit 1
    fi
    # 20 символів: літери, цифри й символи, які приймають майже всі сайти
    set +o pipefail  # head закриває потік з /dev/urandom — tr отримує SIGPIPE, це нормально
    if [ "$mode" = alnum ]; then
      pw=$(LC_ALL=C tr -dc 'A-Za-z' </dev/urandom | head -c 2)$(LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)$(LC_ALL=C tr -dc '0-9' </dev/urandom | head -c 2)
    else
      pw=$(LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)$(LC_ALL=C tr -dc '!#%+' </dev/urandom | head -c 2)$(LC_ALL=C tr -dc '0-9' </dev/urandom | head -c 2)
    fi
    set -o pipefail
    [ ${#pw} -eq 20 ] || { echo "Не вдалося згенерувати пароль" >&2; exit 1; }
    security add-generic-password -s "$svc" -a "$LOGIN" -w "$pw"
    printf %s "$pw" | pbcopy
    echo "Пароль для $site збережено в Keychain і скопійовано в буфер — вставте Cmd+V."
    ;;
  get)
    security find-generic-password -s "$svc" -a "$LOGIN" -w | tr -d '\n' | pbcopy
    echo "Пароль для $site скопійовано в буфер."
    ;;
  *) echo "Невідома команда: $cmd" >&2; exit 1 ;;
esac
