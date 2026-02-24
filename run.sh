#!/bin/bash

swipl -s src/tesuji -g "load_sgf('games/1.sgf',25),analyze_position."
