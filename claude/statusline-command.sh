#!/bin/bash
# Claude Code status line: emoji labels, colour-coded bars (green <50%, yellow <80%, red).
input=$(cat)
R=$'\033[0m'; DIM=$'\033[2m'; B=$'\033[1;34m'; M=$'\033[1;35m'; C=$'\033[1;36m'

j() { echo "$input" | jq -r "$1 // empty" 2>/dev/null; }
col() { local p=${1%.*}; if [ "$p" -ge 80 ]; then printf '\033[1;31m'; elif [ "$p" -ge 50 ]; then printf '\033[1;33m'; else printf '\033[1;32m'; fi; }
bar() { local p=${1%.*} w=10 f; f=$(( (p * w + 50) / 100 )); [ $f -gt $w ] && f=$w
  printf '%s' "$(col "$p")"; printf '▓%.0s' $(seq 1 $f) 2>/dev/null; [ $f -eq 0 ] && :; printf '%s' "$DIM"; printf '░%.0s' $(seq 1 $((w - f))) 2>/dev/null; [ $f -eq $w ] && :; printf '%s' "$R"; }
k() { local n=$1; if [ "$n" -ge 1000000 ]; then awk -v n="$n" 'BEGIN{v=n/1e6; printf (v==int(v)?"%dM":"%.1fM"), v}'; elif [ "$n" -ge 1000 ]; then echo "$((n / 1000))k"; else echo "$n"; fi; }
sep="  "

cwd=$(j '.workspace.current_dir // .cwd'); [ -z "$cwd" ] && cwd=$(pwd)
out="📁 ${B}$(basename "$cwd")${R}"
br=$(git -C "$cwd" --no-optional-locks symbolic-ref --short -q HEAD 2>/dev/null || git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
[ -n "$br" ] && out+="${sep}🌿 ${M}${br}${R}"

model=$(j '.model.display_name'); eff=$(j '.effort.level'); think=$(echo "$input" | jq -r '.thinking.enabled // empty' 2>/dev/null)

pct=$(j '.context_window.used_percentage'); used=$(j '.context_window.total_input_tokens'); size=$(j '.context_window.context_window_size')
if [ -n "$pct" ]; then
  out+="${sep}🧠 $(bar "$pct") $(col "$pct")${pct%.*}%${R}"
  [ -n "$used" ] && [ -n "$size" ] && out+=" ${DIM}$(k "$used")/$(k "$size")${R}"
fi


# tok/s of the last reply: its output tokens over the time since the turn entry before it
tp=$(echo "$input" | jq -r '.transcript_path // empty' 2>/dev/null)
if [ -f "$tp" ]; then
  tps=$(tail -n 300 "$tp" | jq -rs '
    def t: sub("\\.[0-9]+Z$";"Z") | fromdateiso8601;
    def tms: . as $s | (($s | t) * 1000) + (($s | capture("\\.(?<f>[0-9]{3})") .f // "0") | tonumber);
    [ .[] | select(.timestamp != null) ] as $e
    | ($e | map(.type == "assistant" and .message.usage.output_tokens != null) | rindex(true)) as $i
    | if $i == null or $i == 0 then empty else
        ($e[$i]) as $a
        | ([ $e[:$i][] | select(.type != "assistant") ] | last) as $p
        | if $p == null then empty else
            (($a.timestamp | tms) - ($p.timestamp | tms)) as $ms
            | if $ms > 0 then "\($a.message.usage.output_tokens * 1000 / $ms | round) tok/s" else empty end
          end
      end' 2>/dev/null)
fi
[ -n "$tps" ] && out+="${sep}⚡ ${tps}"
printf '%s' "$out"
out=""; sep=""
if [ -n "$model" ]; then
  out="🤖 ${C}${model}${R}${eff:+${DIM} · ${eff}${R}}"
  [ "$think" = true ] && out+=" 💭"
fi
for w in five_hour seven_day; do
  p=$(j ".rate_limits.$w.used_percentage"); [ -z "$p" ] && continue
  rs=$(j ".rate_limits.$w.resets_at")
  if [ "$w" = five_hour ]; then ic="⏱ 5h"; fmt="%H:%M"; else ic="📅 wk"; fmt="%a %H:%M"; fi
  [ -n "$out" ] && sep="  "; out+="${sep}${ic} $(col "$p")$(printf '%.0f' "$p")%${R}"
  [ -n "$rs" ] && out+=" ${DIM}→$(date -d "@$rs" +"$fmt" 2>/dev/null)${R}"
done

[ -n "$out" ] && printf '\n%s' "$out"
exit 0
