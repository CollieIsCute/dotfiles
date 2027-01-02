#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

while IFS= read -r -d '' file; do
  case "$file" in
  *.tmpl | *.tera | */.chezmoitemplates/* | */modify_* | */remove_*) continue ;;
  # chezmoi renders external manifests as templates even without a .tmpl suffix.
  */.chezmoiexternals/* | */.chezmoiexternal.*) continue ;;
  .github/workflows/*) yamlfmt -conf .yamlfmt -lint "$file" ;;
  *.sh | *.bash) shfmt -w "$file" ;;
  *.fish) fish_indent -w "$file" ;;
  *.lua) stylua --config-path stylua.toml "$file" ;;
  *.toml) taplo fmt "$file" ;;
  *.ps1)
    pwsh -NoProfile -NonInteractive -CommandWithArgs '
      $ErrorActionPreference = "Stop"
      $source = [IO.File]::ReadAllText($args[0])
      if ($source.Length) {
        $formatted = Invoke-Formatter -ScriptDefinition $source -Settings CodeFormattingOTBS
        [IO.File]::WriteAllText($args[0], $formatted)
      }
    ' "$file"
    ;;
  *) yamlfmt -conf .yamlfmt "$file" ;;
  esac
done < <(git ls-files -z -- '*.sh' '*.bash' '*.fish' '*.lua' '*.toml' '*.ps1' '*.yaml' '*.yml' \
  home/dot_clang-format .yamlfmt)
