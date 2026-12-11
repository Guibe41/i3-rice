#!/bin/bash
# 5 áreas sempre visíveis; a ativa fica em fundo branco-creme. Clique troca de área.
names=(1 2 3 4 5)
render() {
  foc=$(i3-msg -t get_workspaces | jq -r '.[]|select(.focused)|.num')
  out=""
  for i in 1 2 3 4 5; do
    n=${names[$((i-1))]}
    if [ "$i" = "$foc" ]; then
      out+="%{A1:i3-msg workspace number $i:}%{B#f4efe3}%{F#1b2a26}  $n  %{F-}%{B-}%{A}"
    else
      out+="%{A1:i3-msg workspace number $i:}%{F#6f8f82}  $n  %{F-}%{A}"
    fi
  done
  echo "$out"
}
render
i3-msg -t subscribe -m '["workspace"]' | while read -r _; do render; done
