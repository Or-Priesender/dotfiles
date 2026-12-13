#!/bin/bash
# Prints: branch* · model · context% · 5h usage% ↻time-to-reset · 7d usage%
# Missing rate limits (API-key login, or before the first reply) show as "-" and are left out.
IFS=$'\t' read -r model pct dir h5 h5reset d7 < <(jq -r '[
  .model.display_name,
  (.context_window.used_percentage // 0 | floor),
  .workspace.current_dir,
  (.rate_limits.five_hour.used_percentage // "-" | if type == "number" then floor else . end),
  (.rate_limits.five_hour.resets_at // "-" | if type == "number" then floor else . end),
  (.rate_limits.seven_day.used_percentage // "-" | if type == "number" then floor else . end)
] | @tsv')
dim='\033[2m'; yellow='\033[33m'; red='\033[31m'; reset='\033[0m'

# Color for a percentage: dim under 70, yellow from 70, red from 90.
color() { if [ "$1" -ge 90 ]; then printf '%s' "$red"; elif [ "$1" -ge 70 ]; then printf '%s' "$yellow"; else printf '%s' "$dim"; fi; }

# Seconds until a Unix timestamp, as 2d3h, 2h10m or 35m.
until_reset() {
  local s=$(( $1 - $(date +%s) ))
  [ "$s" -lt 0 ] && s=0
  if [ "$s" -ge 86400 ]; then printf '%dd%dh' $((s / 86400)) $((s % 86400 / 3600))
  elif [ "$s" -ge 3600 ]; then printf '%dh%dm' $((s / 3600)) $((s % 3600 / 60))
  else printf '%dm' $((s / 60)); fi
}

branch=$(git -C "$dir" branch --show-current 2>/dev/null)
[ -n "$branch" ] && [ -n "$(git -C "$dir" status --porcelain -uno 2>/dev/null | head -1)" ] && branch+="*"

out="${branch:+$branch · }${dim}${model} · ${reset}$(color "$pct")${pct}%${reset}"
if [ "$h5" != "-" ]; then
  out+="${dim} · 5h ${reset}$(color "$h5")${h5}%${reset}"
  [ "$h5reset" != "-" ] && out+="${dim} ↻$(until_reset "$h5reset")${reset}"
fi
[ "$d7" != "-" ] && out+="${dim} · 7d ${reset}$(color "$d7")${d7}%${reset}"
printf '%b\n' "$out"
