import sys

for line in sys.stdin:
    mention, lines, chapter = line.split()

    mention = mention.split(":")[1]

    ratio = (int(mention)/int(lines)) * 100

    print(f"{chapter}:{ratio:.2f}%")