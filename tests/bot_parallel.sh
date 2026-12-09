#!/usr/bin/env bash
# Robot po úsecích souběžně: z každého uloženého stavu (každý 5. den posledního běhu) odehraje 5 dní.
# Použití: GODOT=cesta/ke/godot bash tests/bot_parallel.sh [semínka, výchozí "1 2 3"]
# Uložené stavy vznikají celým během robota (test_playthrough.gd) a každý úsek je na konci obnoví.
# Úseky začínají ze stavů minulého běhu, takže po změně hry ukazují její vliv na každé období zvlášť; celý běh to nenahrazuje.
GODOT=${GODOT:-godot}
SEEDS=${*:-1 2 3}
DIR=$("$GODOT" --headless --path . -s res://tests/bot_dir.gd 2>/dev/null | tail -1)
OUT=$(mktemp -d)
for s in $SEEDS; do
	for f in "$DIR"/seed${s}_day*.json; do
		[ -e "$f" ] || { echo "seed $s: žádný uložený stav, nejdřív BOT_SEED=$s celý běh"; continue; }
		d=${f##*_day}; d=${d%.json}
		BOT_SEED=$s BOT_FROM=$d "$GODOT" --headless --path . -s res://tests/test_playthrough.gd > "$OUT/s${s}_d$(printf %03d $d).log" 2>&1 &
		while [ "$(jobs -r | wc -l)" -ge "${BOT_JOBS:-10}" ]; do wait -n; done
	done
done
wait
mv -f "$DIR"/next/* "$DIR"/ 2>/dev/null
# úsek, který kapitolu dohrál dřív: stavy semínka za tímto dnem patří starému běhu
for f in "$OUT"/*.log; do
	end=$(grep -oE "INFO úsek seed [0-9]+ den [0-9]+ až [0-9]+, kapitola" "$f" | grep -oE "[0-9]+" | sed -n '1p;3p' | tr '
' ' ')
	[ -n "$end" ] || continue
	set -- $end
	for g in "$DIR"/seed$1_day*.json; do
		d=${g##*_day}; d=${d%.json}
		[ "$d" -gt "$2" ] 2>/dev/null && rm -f "$g" "$g.bot"
	done
done
for f in "$OUT"/*.log; do
	grep -E "FAIL|SCRIPT ERROR|INFO den|INFO úsek" "$f" | tail -3
done
rm -rf "$OUT"
