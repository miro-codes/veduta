#!/bin/sh
# Puts page.html into app/page.blood, so that the program is one file.
set -e
cd "$(dirname "$0")"
{ printf 'namespace app.page\n\n/// The page that shows a world. Made from page.html by page.sh.\npub const PAGE: str = r##"'; cat page.html; echo '"##'; } > app/page.blood
