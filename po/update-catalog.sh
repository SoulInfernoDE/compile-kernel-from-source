#!/usr/bin/env bash
#
# Refresh the translation catalogs of kernel_upgrade and kernel_upgrade_gui.
#
#   po/update-catalog.sh          extract messages, merge them into po/<lang>.po,
#                                 compile locale/<lang>/LC_MESSAGES/kernel_upgrade.mo
#   po/update-catalog.sh --check  only verify that every message is translated
#
# Needs the "gettext" package (xgettext, msgmerge, msgfmt, msgcmp).
set -euo pipefail
cd "$(dirname "$(realpath "$0")")/.."

DOMAIN=kernel_upgrade
LANGS=(de es fr it ja pl pt_BR ru zh_CN)
POT=$(mktemp --suffix=.pot)   # template, only needed while this script runs
trap 'rm -f "$POT"' EXIT

# Keywords: the script's t/say/info/ok/err/die/update_failed and stage (2nd argument);
# the GUI's _(), N_() and C_(context, message).
xgettext --language=Shell --from-code=UTF-8 -k -kt -ksay -kinfo -kok -kerr -kdie -kupdate_failed -kstage:2 \
         --package-name="$DOMAIN" -o po/.script.pot kernel_upgrade
xgettext --language=Python --from-code=UTF-8 -k -k_ -kN_ -kC_:1c,2 \
         --package-name="$DOMAIN" -o po/.gui.pot kernel_upgrade_gui
msgcat --use-first -o "$POT" po/.script.pot po/.gui.pot
rm -f po/.script.pot po/.gui.pot

status=0
for lang in "${LANGS[@]}"; do
    if [ "${1:-}" != --check ]; then
        msgmerge --quiet --update --backup=none --no-fuzzy-matching "po/$lang.po" "$POT"
        mkdir -p "locale/$lang/LC_MESSAGES"
        msgfmt --check -o "locale/$lang/LC_MESSAGES/$DOMAIN.mo" "po/$lang.po"
    fi
    if ! msgcmp "po/$lang.po" "$POT"; then
        echo "po/$lang.po: untranslated messages (see above)" >&2
        status=1
    fi
done
exit $status
