### Part 1. Searching through multiple files: finding and counting names

**Question 1**: What would the `ls` command look like if you wanted to list all separate chapters, but not the files with front- and backmatter, and not the file containing the combined chapters called `chapters_all.txt`? **(1 point)**

```bash
ls chapter[0-1][0-9].txt
```

---

**Question 2**: What does the command look like to find all instances of Dinah in any of the chapters, but not in the the front- and backmatter? **(1 point)**

```bash
grep Dinah chapter[0-1][0-9].txt # if chapters_all.txt should NOT be included
grep Dinah chapter* # if chapters_all.txt should be included
```

---

**Question 3**: `grep -c`, together with the filename wildcard you wrote before, to look for the number of occurrences of the word Alice in each of the chapters. What command would achieve this? **(1 point)**

```bash
grep -c Alice chapter[0-1][0-9].txt
```

---

**Question 4**: Write a Bash script that does the following: **(4 points)**

- count the number of lines mentioning Alice in each of the chapters and write the resulting list to a file;
- count the number of lines in each chapter and write the resulting list to a file;
- use the paste command to put these two lists side-by-side and send the result to standard out;
- remove the two files you created in the first two commands.

```bash
#!/bin/bash
grep -c Alice chapter[0-1][0-9].txt > alice_occurences.txt
wc -l --total=never chapter[0-1][0-9].txt > line_counts.txt
paste alice_occurences.txt line_counts.txt
rm alice_occurences.txt line_counts.txt
```

To run:

```bash
chmod u+x script.sh
./script.sh
```

---

**Question 5**: Write a Python script that reads in the result of Question 4 from standard input and prints out the proportion of lines that mention Alice for each chapter. The script should not open the chapters themselves, it should only look at the numbers printed out by your answer to Question 4. **(3 points)**

```python
import sys

for line in sys.stdin:
    mention, lines, chapter = line.split()

    mention = mention.split(":")[1]

    # technically, we should always +1 to lines
    # because wc -l returns the number of newline chars
    ratio = (int(mention)/int(lines)) * 100

    print(f"{chapter}:{ratio:.2f}%")
```

To run:

```bash
./script.sh | python3 script.py
```

### Part 2. Combining commands in pipelines: Making a list with word counts

**Question 6**: Give the full pipeline, that takes us from tokenized.txt to a list of types with token counts. **(2 points)**

```bash
tr ' ' '\n' < tokenized.txt | sort | uniq -c
```

**Question 7**: Describe why we need those options? (Note: the answer may again depend on your language settings.) **(2 points)**

Since we want the results sorted by frequency, we need to sort based on the numeric counts at the beginning of each line rather than by string literals. The `-n` option makes sort perform a numeric comparison, so the frequencies are compared as numbers instead of strings. By default, sort orders in ascending order, but we want the words with the largest frequencies first, so we use `-r` to reverse the order. Therefore, `-nr` gives a descending numeric sort by frequency.

### Part 3. Distribution of frequencies

**Question 8**: Write a sed command that removes any number of line initial spaces. **(2 points)**

```bash
tr ' ' '\n' < tokenized.txt | sort | uniq -c | head -n5 | sed -E 's/^ +//'
```

**Question 9**: Give the full pipeline that takes us from tokenized.txt to a sorted list of frequencies of frequencies. **(3 points)**

```bash
tr ' ' '\n' < tokenized.txt | sort | uniq -c | sort -nr | sed -E 's/^ +//' | cut -d ' ' -f1
```

### Part 4. Counting pairs, triples of words

```bash
tr ' ' '\n' < tokenized/tokenized.txt > one_token_per_line
tail -n+2 one_token_per_line > one_token_per_line_shifted
```

**Question 10**: What are the top 20 most frequent bigrams in the material? **(2 points)**

```bash
paste one_token_per_line one_token_per_line_shifted | sort | uniq -c | sort -nr | head -n20 | sed -E 's/ +//'
```

Output:

```bash
460 ,	and
427 .	‘
397 ,	’
330 ’	said
282 !	’
241 ’	‘
207 said	the
199 ,	‘
188 .	’
169 ‘	i
157 ?	’
129 of	the
115 said	alice
108 ’	the
97 in	a
83 ,	i
82 and	the
79 it	was
78 in	the
78 alice	,
```

**Question 11**: Extend the method to counting trigrams. Give all the commands needed to go from tokenized.txt to a sorted list of trigrams, most frequent first. These commands may write intermediate files, but try to use pipelines where you can to avoid writing files. **(3 points)**

```bash
tr ' ' '\n' < tokenized/tokenized.txt > one_token_per_line
tail -n+2 one_token_per_line > one_token_per_line_shifted
tail -n+3 one_token_per_line > one_token_per_line_shifted_twice
paste one_token_per_line one_token_per_line_shifted one_token_per_line_shifted_twice | sort | uniq -c | sort -nr | head -n20 | sed -E 's/ +//'
```

**Question 12**: If you look at the most frequent combinations, you will notice many of them contain punctuation marks and are thus not very interesting. Use egrep with the -v option to filter out these trigrams. Give the egrep command/commands. **(2 points)**

```bash
paste one_token_per_line one_token_per_line_shifted one_token_per_line_shifted_twice | grep -Ev '[,!‘’*.]' | sort | uniq -c | sort -nr | sed -E 's/ +//' | head -n20
```

Output:

```bash
53 the	mock	turtle
30 the	march	hare
29 said	the	king
21 the	white	rabbit
20 said	the	hatter
19 said	to	herself
19 said	the	mock
18 said	the	caterpillar
17 she	went	on
17 she	said	to
17 said	the	gryphon
17 as	she	could
15 said	the	duchess
15 one	of	the
14 said	the	cat
12 said	the	queen
12 minute	or	two
11 there	was	a
11 said	to	the
11 out	of	the
```

**Question 13**: What are the 10 most common combinations? **(1 point)**

```bash
paste one_token_per_line one_token_per_line_shifted one_token_per_line_shifted_twice | grep -Ev '[,!‘’*.]' | sort | uniq -c | sort -nr | sed -E 's/ +//' | head -n10
```

Output:

```bash
53 the	mock	turtle
30 the	march	hare
29 said	the	king
21 the	white	rabbit
20 said	the	hatter
19 said	to	herself
19 said	the	mock
18 said	the	caterpillar
17 she	went	on
17 she	said	to
```

**Question 14**: Write a pipeline that takes the original format (like for instance in chapters_all.txt) and gives a tokenized version, where all tokens are separated by a single (!) space. You do not have to lowercase the tokens. **(4 points)**

We can substitute the sequences we want to keep, run tokenization on all the punctuation symbols and substitute the sequences back again.

```bash
cat chapters/chapters_all.txt |\
 sed -E 's/’ve/xVEx/g' |\
 sed -E 's/’s/xSx/g' |\
 sed -E 's/’ll/xLLx/g' |\
 sed -E 's/n’t/xNTx/g' |\
 sed -E 's/’d/xDx/g' |\
 sed -E 's/([[:punct:]])/ \1 /g' |\
 sed -E 's/ +/ /g' |\
 sed -E 's/^ +| +$//g' |\
 sed -E 's/xVEx/’ve/g' |\
 sed -E 's/xSx/’s/g' |\
 sed -E 's/xLLx/’ll/g' |\
 sed -E 's/xNTx/n’t/g' |\
 sed -E 's/xDx/’d/g'
```
