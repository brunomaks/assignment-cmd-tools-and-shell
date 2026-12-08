### Part 1. Searching through multiple files: finding and counting names

**Question 1**: What would the `ls` command look like if you wanted to list all separate chapters, but not the files with front- and backmatter, and not the file containing the combined chapters called `chapters_all.txt`? **(1 point)**

```bash
cd chapters # script is in this dir
ls chapter??.txt
```

Output:

```bash
chapter01.txt
chapter02.txt
chapter03.txt
chapter04.txt
chapter05.txt
chapter06.txt
chapter07.txt
chapter08.txt
chapter09.txt
chapter10.txt
chapter11.txt
chapter12.txt
```

**Question 2**: What does the command look like to find all instances of Dinah in any of the chapters, but not in the the front- and backmatter? **(1 point)**

```bash
grep Dinah chapter[0-1][0-9].txt # if chapters_all.txt should NOT be included
grep Dinah chapter* # if chapters_all.txt should be included
```

Output:

```bash
chapter01.txt:talking again. ‘Dinah’ll miss me very much to-night, I should think!’
chapter01.txt:(Dinah was the cat.) ‘I hope they’ll remember her saucer of milk at
chapter01.txt:tea-time. Dinah my dear! I wish you were down here with me! There are no
chapter01.txt:Dinah, and saying to her very earnestly, ‘Now, Dinah, tell me the truth:
chapter02.txt:about it. And yet I wish I could show you our cat Dinah: I think you’d
chapter03.txt:‘I wish I had our Dinah here, I know I do!’ said Alice aloud, addressing
chapter03.txt:‘And who is Dinah, if I might venture to ask the question?’ said the
chapter03.txt:‘Dinah’s our cat. And she’s such a capital one for catching mice you
chapter03.txt:‘I wish I hadn’t mentioned Dinah!’ she said to herself in a melancholy
chapter03.txt:cat in the world! Oh, my dear Dinah! I wonder if I shall ever see you
chapter04.txt:a rabbit! I suppose Dinah’ll be sending me on messages next!’ And she
chapter04.txt:think,’ Alice went on, ‘that they’d let Dinah stop in the house if it
chapter04.txt:out as loud as she could, ‘If you do. I’ll set Dinah at you!’
```

**Question 3**: `grep -c`, together with the filename wildcard you wrote before, to look for the number of occurrences of the word Alice in each of the chapters. What command would achieve this? **(1 point)**

```bash
grep -c Alice chapter[0-1][0-9].txt
```

Output:

```bash
chapter01.txt:28
chapter02.txt:24
chapter03.txt:23
chapter04.txt:31
chapter05.txt:35
chapter06.txt:43
chapter07.txt:51
chapter08.txt:38
chapter09.txt:51
chapter10.txt:30
chapter11.txt:16
chapter12.txt:23
```

**Question 4**: Write a Bash script that does the following: **(4 points)**

- count the number of lines mentioning Alice in each of the chapters and write the resulting list to a file;
- count the number of lines in each chapter and write the resulting list to a file;
- use the paste command to put these two lists side-by-side and send the result to standard out;
- remove the two files you created in the first two commands.

I have created a file called script.sh in `chapters/`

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

Output:

```bash
chapter01.txt:28	   212 chapter01.txt
chapter02.txt:24	   201 chapter02.txt
chapter03.txt:23	   244 chapter03.txt
chapter04.txt:31	   261 chapter04.txt
chapter05.txt:35	   296 chapter05.txt
chapter06.txt:43	   317 chapter06.txt
chapter07.txt:51	   339 chapter07.txt
chapter08.txt:38	   303 chapter08.txt
chapter09.txt:51	   317 chapter09.txt
chapter10.txt:30	   299 chapter10.txt
chapter11.txt:16	   258 chapter11.txt
chapter12.txt:23	   283 chapter12.txt
```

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
./script.sh | python3 ../script.py
```

Output:

```bash
chapter01.txt:13.21%
chapter02.txt:11.94%
chapter03.txt:9.43%
chapter04.txt:11.88%
chapter05.txt:11.82%
chapter06.txt:13.56%
chapter07.txt:15.04%
chapter08.txt:12.54%
chapter09.txt:16.09%
chapter10.txt:10.03%
chapter11.txt:6.20%
chapter12.txt:8.13%
```

### Part 2. Combining commands in pipelines: Making a list with word counts

**Question 6**: Give the full pipeline, that takes us from tokenized.txt to a list of types with token counts. **(2 points)**

```bash
cd .. # make sure we are in project root
tr ' ' '\n' < tokenized.txt | sort | uniq -c
```

Output:

```bash
    450 !
     51 (
     56 )
     60 *
   2418 ,
    264 --
    989 .
    233 :
    194 ;
    202 ?
      7 [
      2 ]
      4 _
   1115 ‘
   1112 ’
     61 “
     52 ”
    631 a
      1 abide
      1 able
··· # truncated output to 20 lines
```

**Question 7**: Describe why we need those options? (Note: the answer may again depend on your language settings.) **(2 points)**

Since we want the results sorted by frequency, we need to sort based on the numeric counts at the beginning of each line rather than by string literals. The `-n` option makes sort perform a numeric comparison, so the frequencies are compared as numbers instead of strings. By default, sort orders in ascending order, but we want the words with the largest frequencies first, so we use `-r` to reverse the order. Therefore, `-nr` gives a descending numeric sort by frequency.

### Part 3. Distribution of frequencies

**Question 8**: Write a sed command that removes any number of line initial spaces. **(2 points)**

```bash
# using head -n5, following the example
tr ' ' '\n' < tokenized.txt | sort | uniq -c | head -n5 | sed -E 's/^ +//'
```

Output:

```bash
450 !
51 (
56 )
60 *
2418 ,
```

**Question 9**: Give the full pipeline that takes us from tokenized.txt to a sorted list of frequencies of frequencies. **(3 points)**

```bash
tr ' ' '\n' < tokenized/tokenized.txt | sort | uniq -c | sed -E 's/^ +//' | cut -d ' ' -f1 | sort -n | uniq -c | sort -nr | head -n20
```

Output:

```bash
   1151 1
    400 2
    227 3
    149 4
     93 5
     59 7
     59 6
     49 8
     35 10
     34 9
     26 13
     25 14
     20 11
     17 12
     13 15
     10 18
      9 25
      9 17
      9 16
      7 30
... # truncated
```

### Part 4. Counting pairs, triples of words

At first, `one_token_per_line` has to be created

```bash
tr ' ' '\n' < tokenized/tokenized.txt > one_token_per_line
tail -n+2 one_token_per_line > one_token_per_line_shifted
```

**Question 10**: What are the top 20 most frequent bigrams in the material? **(2 points)**

```bash
paste one_token_per_line one_token_per_line_shifted | sort | uniq -c | sort -nr | head -n20 | sed -E 's/^ +//'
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

Solution with files:

```bash
tr ' ' '\n' < tokenized/tokenized.txt > one_token_per_line
tail -n+2 one_token_per_line > one_token_per_line_shifted
tail -n+3 one_token_per_line > one_token_per_line_shifted_twice
paste one_token_per_line one_token_per_line_shifted one_token_per_line_shifted_twice | sort | uniq -c | sort -nr | head -n20 | sed -E 's/^ +//'
```

Solution without files:

```bash
paste \
<(tr ' ' '\n' < tokenized/tokenized.txt) \
<(tr ' ' '\n' < tokenized/tokenized.txt | tail -n+2) \
<(tr ' ' '\n' < tokenized/tokenized.txt | tail -n+3) \
| sort | uniq -c | sort -nr | head -n20 | sed -E 's/^ +//'
```

Output:

```bash:
216 ,	’	said
203 ’	said	the
115 ’	said	alice
110 .	’	‘
69 .	‘	i
65 !	’	said
59 ,	’	the
54 *	*	*
53 the	mock	turtle
50 alice	.	‘
48 !	’	‘
47 ’	‘	i
44 ?	’	‘
42 ?	’	said
42 ,	and	the
39 said	alice	,
35 ,	and	she
33 said	alice	.
32 ,	you	know
31 ,	’	she
```

**Question 12**: If you look at the most frequent combinations, you will notice many of them contain punctuation marks and are thus not very interesting. Use egrep with the -v option to filter out these trigrams. Give the egrep command/commands. **(2 points)**

This depends on the previous solution where files were created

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
 sed -E 's/’ve/ xVEx /g' |\
 sed -E 's/’s/ xSx /g' |\
 sed -E 's/’ll/ xLLx /g' |\
 sed -E 's/n’t/ xNTx /g' |\
 sed -E 's/’d/ xDx /g' |\
 sed -E 's/([[:alpha:]])-([[:alpha:]])/\1xHYPx\2/g' |\
 sed -E 's/([[:punct:]])/ \1 /g' |\
 sed -E 's/xHYPx/-/g' |\
 sed -E 's/^ +| +$//g' |\
 sed -E 's/xVEx/’ve/g' |\
 sed -E 's/xSx/’s/g' |\
 sed -E 's/xLLx/’ll/g' |\
 sed -E 's/xNTx/n’t/g' |\
 sed -E 's/xDx/’d/g' |\
 sed -E 's/ +/ /g'
```

Output:

```bash
CHAPTER I . Down the Rabbit - Hole

Alice was beginning to get very tired of sitting by her sister on the
bank , and of having nothing to do : once or twice she had peeped into the
book her sister was reading , but it had no pictures or conversations in
it , ‘ and what is the use of a book , ’ thought Alice ‘ without pictures or
conversations ? ’

So she was considering in her own mind ( as well as she could , for the
hot day made her feel very sleepy and stupid ) , whether the pleasure
of making a daisy - chain would be worth the trouble of getting up and
picking the daisies , when suddenly a White Rabbit with pink eyes ran
close by her .

There was nothing so VERY remarkable in that ; nor did Alice think it so
VERY much out of the way to hear the Rabbit say to itself , ‘ Oh dear !
Oh dear ! I shall be late ! ’ ( when she thought it over afterwards , it
occurred to her that she ought to have wondered at this , but at the time
it all seemed quite natural ) ; but when the Rabbit actually TOOK A WATCH
OUT OF ITS WAISTCOAT - POCKET , and looked at it , and then hurried on ,
... # truncated
```
