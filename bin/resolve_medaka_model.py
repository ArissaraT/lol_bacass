#!/usr/bin/env python
"""Map a basecalling model to a Medaka model.

An unknown basecalling model or basecalling model without an appropriate
Medaka model will explode with a large stderr message and exit non-zero.
A happy basecalling model will print a Medaka model to stdout and exit 0.
"""

# Delegating this to a Python script seems overkill but allows us to
# expand to more complex logic trivially in future.
# Plus I don't want to write this in Groovy right now.


import csv
import os
import sys
import textwrap
import argparse

def main(args):
    """Entry point."""
    model = ""
    with open(args.model_tsv) as tsv:
        for row in csv.DictReader(tsv, delimiter='\t'):
            if row["basecall_model_name"] == args.basecaller_cfg:
                model_type = str(args.model_type)
                model = row[model_type]
                reason = row["medaka_nomodel_reason"]
    if model == "-" or model == "":
        print("")
    else:
        print(model)

def argparser():
    """Argument parser for entry point."""
    parser = argparse.ArgumentParser(prog='resolve_medaka_model.py')
    parser.add_argument("-f","--model_tsv", type=str)
    parser.add_argument("-m","--basecaller_cfg", type=str)
    parser.add_argument("-t","--model_type", type=str, choices=['medaka_variant','medaka_consensus'])
    args = parser.parse_args()
    return args

if __name__ == "__main__":
    args = argparser()
    main(args)
