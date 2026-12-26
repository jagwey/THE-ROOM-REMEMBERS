"""Deprecated entry point: walk is baked by bake_noroi_n2.py together with the other 14 clips.

Kept so existing commands keep working; all arguments are forwarded unchanged
(``--apply`` writes the full 15 clip / 85 frame set).
"""
from bake_noroi_n2 import main

if __name__ == "__main__":
    main()
