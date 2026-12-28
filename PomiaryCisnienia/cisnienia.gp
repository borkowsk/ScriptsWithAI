set terminal pngcairo size 1400,700 enhanced font "Sans,11"
set output "wykres_cisnienia.png"

set datafile separator "\t"
set datafile missing "null"
set key top left box opaque

# Konfiguracja osi czasu przez timecolumn
set xdata time
set format x "%d.%m.%Y\n%H:%M"
set xlabel "Data i godzina pomiaru"

# Podziałka osi X co 6 godzin (6 * 3600 = 21600 sekund) - zmień np. na 43200 dla 12h
#set xtics 21600
set mxtics 3

# Lewa oś Y (y1) - Tętno
set ylabel "Tętno [ud./min]" tc rgb "#2b83ba"
set ytics nomirror tc rgb "#2b83ba"
set yrange [40:160]

# Prawa oś Y (y2) - Ciśnienie krwi
set y2label "Ciśnienie krwi [mmHg]" tc rgb "#d7191c"
set y2tics nomirror tc rgb "#d7191c"
set y2range [50:210]

set grid xtics ytics lt 0 lw 1 lc rgb "#cccccc"
set title "Historia pomiarów ciśnienia krwi i tętna" font "Sans,14"

# Definicja funkcji pomocniczej zwracającej pełny czas z kolumn 1 i 2
czas(col1, col2) = timecolumn(1, "%Y-%m-%d") + (strptime("%H:%M", stringcolumn(2)))
set xtics rotate by -45

plot "pomiary_cisnienia.tsv" every ::1 using (czas(1,2)):3:xtic(stringcolumn(1)[6:10]." ".stringcolumn(2)) axes x1y2 with linespoints pt 7 ps 1.2 lw 2 lc rgb "#d7191c" title "Skurczowe (SYS)", \
     ""                      every ::1 using (czas(1,2)):4 axes x1y2 with linespoints pt 7 ps 1.2 lw 2 lc rgb "#fdae61" title "Rozkurczowe (DIA)", \
     ""                      every ::1 using (czas(1,2)):5 axes x1y1 with linespoints pt 5 ps 1.1 lw 2 lc rgb "#2b83ba" title "Tętno (PUL)"

