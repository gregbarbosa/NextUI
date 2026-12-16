#!/bin/sh
# governor.sh - CPU governor controller for TG5040
# Usage: governor.sh <mode>
# Modes: auto, performance, powersave

MODE="$1"
[ -z "$MODE" ] && MODE="auto"

set_policy() {
	local policy_path="$1"
	local governor="$2"
	local max_type="$3"  # "second_max", "max", or "mid"
	
	[ -f "$policy_path/scaling_available_frequencies" ] || return 0
	# Shell builtins only: this runs around every app launch, and each
	# cat/tr/grep/sort/head/tail process costs several ms on this CPU.
	local freqs sorted new f s placed
	read -r freqs < "$policy_path/scaling_available_frequencies"
	sorted=""
	for f in $freqs; do
		new=""
		placed=0
		for s in $sorted; do
			if [ $placed -eq 0 ] && [ "$f" -lt "$s" ]; then
				new="$new $f"
				placed=1
			fi
			new="$new $s"
		done
		[ $placed -eq 0 ] && new="$new $f"
		sorted="$new"
	done
	set -- $sorted
	[ $# -gt 0 ] || return 0
	local count=$# idx
	MIN_FREQ=$1
	
	case "$max_type" in
		second_max)
			idx=$((count - 1))
			[ $idx -lt 1 ] && idx=1
			;;
		max)
			idx=$count
			;;
		mid)
			idx=$(( (count + 1) / 2 ))
			;;
		*)
			idx=$count
			;;
	esac
	eval "MAX_FREQ=\${$idx}"
	
	echo "$governor" > "$policy_path/scaling_governor" 2>/dev/null || true
	echo "$MIN_FREQ" > "$policy_path/scaling_min_freq"
	echo "$MAX_FREQ" > "$policy_path/scaling_max_freq"
}

case "$MODE" in
	auto)
		# schedutil governor, min freq to one step below max (408-1800 MHz on TG5040)
		set_policy /sys/devices/system/cpu/cpufreq/policy0 "schedutil" "second_max"
		;;
	performance)
		# performance governor, max freq (2000 MHz on TG5040)
		set_policy /sys/devices/system/cpu/cpufreq/policy0 "performance" "max"
		;;
	powersave)
		# conservative governor, min freq to midpoint max (408-1200 MHz on TG5040)
		set_policy /sys/devices/system/cpu/cpufreq/policy0 "conservative" "mid"
		;;
	*)
		echo "governor.sh: unknown mode '$MODE'" >&2
		echo "  Valid modes: auto, performance, powersave" >&2
		exit 1
		;;
esac
