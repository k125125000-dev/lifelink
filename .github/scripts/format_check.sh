#!/usr/bin/env bash
# Fails when any file is not formatted, and prints the required diff.
dart format lib test tool
git diff --exit-code -U1 -- lib test tool
