if (ARGC < 1) {
    print "Błąd: Podaj nazwę pliku TSV jako parametr!"
    print "Użycie: gnuplot -c cisnienia2.gp <plik_wejsciowy.tsv>"
    exit
}

INPUT_FILE = ARG1

# Kompatybilne wyszukiwanie ostatniej kropki za pomocą strstrt
BASE_NAME = INPUT_FILE
pos = strstrt(BASE_NAME, ".")
while (pos > 0) {
    if (strstrt(BASE_NAME[pos+1:*], ".") == 0) {
        if (pos > 1) {
            BASE_NAME = BASE_NAME[1 : pos - 1]
        }
        break
    }
    pos = pos + strstrt(BASE_NAME[pos+1:*], ".")
}

OUTPUT_FILE = BASE_NAME . ".png"
print "Generuję wykres: " . INPUT_FILE . " -> " . OUTPUT_FILE

set terminal pngcairo size 1600,750 enhanced font "Sans,10"
set output OUTPUT_FILE
set bmargin 6

set datafile separator "\t"
set datafile missing "null"
set key top left box opaque

# Konfiguracja osi czasu ze zmniejszoną czcionką podpisów (font ",8")
set xdata time
set xtics nomirror 43200 format "" rotate by 90 right font ",8"
set xlabel "Data pomiaru" offset 0,-3.0

# Lewa oś Y (y1) - Tętno
set ylabel "Tętno [ud./min]" tc rgb "#2b83ba"
set ytics nomirror tc rgb "#2b83ba"
set yrange [40:160]

# Prawa oś Y (y2) - Ciśnienie krwi
set y2label "Ciśnienie krwi [mmHg]" tc rgb "#d7191c"
set y2tics nomirror tc rgb "#d7191c"
set y2range [50:210]

set grid xtics ytics lt 0 lw 1 lc rgb "#cccccc"
set title "Historia pomiarów ciśnienia krwi i tętna (" . BASE_NAME . ")" font "Sans,14" noenhanced

czas(col1, col2) = timecolumn(1, "%Y-%m-%d") + (strptime("%H:%M", stringcolumn(2)))

ostatnia_data = ""
etykieta(col1) = (stringcolumn(col1) eq ostatnia_data) ? "" : (ostatnia_data = stringcolumn(col1), stringcolumn(col1)[9:10].".".stringcolumn(col1)[6:7].".".stringcolumn(col1)[1:4])

plot INPUT_FILE every ::1 using (czas(1,2)):3:xtic(etykieta(1)) axes x1y2 with linespoints pt 7 ps 1.0 lw 1.8 lc rgb "#d7191c" title "Skurczowe (SYS)", \
     ""         every ::1 using (czas(1,2)):4                  axes x1y2 with linespoints pt 7 ps 1.0 lw 1.8 lc rgb "#fdae61" title "Rozkurczowe (DIA)", \
     ""         every ::1 using (czas(1,2)):5                  axes x1y1 with linespoints pt 5 ps 0.9 lw 1.8 lc rgb "#2b83ba" title "Tętno (PUL)"

