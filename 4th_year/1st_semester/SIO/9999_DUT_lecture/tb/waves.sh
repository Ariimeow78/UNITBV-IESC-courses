#!/bin/sh
# Turns the output of tb_waves into coloured tikz-timing figures.
# Usage: waves.sh <simulation output> <output folder>
set -eu

log=$1
out=$2

# make_figure <name> <signals shown>
make_figure() {
  awk -v name="$1" -v signals="$2" '
    # remember the value of every signal, in every cycle of this figure
    $2 == name {
      n++
      for (i = 3; i <= NF; i++) {
        split($i, pair, "=")
        value[pair[1], n] = pair[2]
      }
    }

    # print one box that is "cycles" long (one cycle = 2 units)
    function box(signal, v, cycles,    colour) {
      if (signal !~ /^(PADDR|PWDATA|PRDATA|temp_i|pwm_o|state)$/) {  # 1 bit: high or low
        printf " %d%s", 2 * cycles, v ? "H" : "L"
        return
      }
      colour = (v == "BOOST" || v == "OVERTEMP") ? "tpink" : "tblueL"
      if (v ~ /^0x/) v = "0x" toupper(substr(v, 3))
      printf " [timing/d/background/.style={fill=%s}]%dD{%s}", colour, 2 * cycles, v
    }

    END {
      print "\\begin{tikztimingtable}[timing/xunit=0.55cm, timing/yunit=2ex]"

      printf "\\texttt{PCLK} &"
      for (c = 1; c <= n; c++) printf " HL"
      print " \\\\"

      count = split(signals, list, " ")
      for (s = 1; s <= count; s++) {
        signal = list[s]
        printf "\\texttt{\\detokenize{%s}} &", signal

        len = 0
        for (c = 1; c <= n; c++) {
          len++
          # the box ends when the next value is different
          if (c == n || value[signal, c + 1] != value[signal, c]) {
            box(signal, value[signal, c], len)
            len = 0
          }
        }
        print " \\\\"
      }

      print "\\end{tikztimingtable}"
    }
  ' "$log" > "$out/$1.tex"
}

make_figure write    "PSEL PENABLE PWRITE PADDR PWDATA PSLVERR state pwm_o"
make_figure read     "PSEL PENABLE PWRITE PADDR PRDATA PSLVERR"
make_figure error    "PSEL PENABLE PWRITE PADDR PWDATA PSLVERR"
make_figure boost    "temp_i boost_i state pwm_o"
make_figure overtemp "temp_i PSEL PENABLE PWDATA alarm_clear state pwm_o alarm_o"
