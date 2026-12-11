#!/bin/bash
pgrep -f "i3/lock.py" >/dev/null || python3 ~/.config/i3/lock.py
