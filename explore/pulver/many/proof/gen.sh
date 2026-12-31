#!/bin/bash
# Writes the four files on the pulverizers' turns.
cd "$(dirname "$0")"
python3 mills.py sums > ManyMills.src
for m in 0 1 2 3; do python3 mills.py turn $m > ManyMove$m.src; done
python3 bal.py ManyMills.src ManyMove?.src
