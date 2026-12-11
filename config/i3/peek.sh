#!/bin/bash
# Super+D: esconde todas as janelas da área atual; segundo toque traz de volta
S=/tmp/i3-peek-state
if [ -f "$S" ]; then
  ws=$(head -1 "$S")
  tail -n +2 "$S" | while read -r id; do
    i3-msg "[con_id=$id] move to workspace \"$ws\"" >/dev/null
  done
  i3-msg "workspace \"$ws\"" >/dev/null
  rm -f "$S"
else
  ws=$(i3-msg -t get_workspaces | jq -r '.[]|select(.focused)|.name')
  ids=$(i3-msg -t get_tree | jq -r --arg n "$ws" '
    .. | objects | select(.type=="workspace" and .name==$n)
    | [.. | objects | select(has("window") and .window != null) | .id] | .[]')
  [ -z "$ids" ] && exit 0
  { echo "$ws"; echo "$ids"; } > "$S"
  for id in $ids; do
    i3-msg "[con_id=$id] move to workspace \"peek-hidden\"" >/dev/null
  done
  i3-msg "workspace \"$ws\"" >/dev/null
fi
