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
