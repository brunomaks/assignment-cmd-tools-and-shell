grep -c Alice chapter[0-1][0-9].txt > alice_occurences.txt
wc -l --total=never chapter[0-1][0-9].txt > line_counts.txt
paste alice_occurences.txt line_counts.txt
rm alice_occurences.txt line_counts.txt


