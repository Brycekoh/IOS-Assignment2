#!/bin/bash
# setup.command — double-click this on macOS to get started
#
# What this does:
#   1. Opens Xcode
#   2. Opens this folder in Finder so you can see all the .swift files
#   3. Shows the setup instructions in Terminal
#
# Why not a ready-made .xcodeproj? Xcode project files are fragile binary
# bundles — one version mismatch and they won't open. Creating a fresh
# project in your Xcode takes 30 seconds and guarantees compatibility.

# Figure out where this script lives so paths work no matter where it's run from
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

clear
cat <<'EOF'
╔══════════════════════════════════════════════════════════════════╗
║              BubblePop — Setup Helper (macOS)                    ║
╚══════════════════════════════════════════════════════════════════╝

STEP 1  Open Xcode
        • File → New → Project…
        • Choose iOS → App → Next
        • Product Name: BubblePop
        • Interface:    SwiftUI
        • Language:     Swift
        • Storage:      None
        • Click Next, choose a save location, click Create

STEP 2  In the new Xcode project, DELETE these two auto-generated files:
        • BubblePopApp.swift
        • ContentView.swift
        (Right-click → Delete → Move to Trash)

STEP 3  Drag the following into the "BubblePop" group in Xcode
        (the yellow folder under the blue project icon):

             Models/       (whole folder)
             ViewModels/   (whole folder)
             Views/        (whole folder)
             BubblePopApp.swift

        When Xcode asks:
        ☑ Copy items if needed
        ☑ Create groups
        ☑ Add to targets: BubblePop

STEP 4  Press ⌘R to build and run.

────────────────────────────────────────────────────────────────────
I'll open Finder now so you can see the files to drag.
Xcode will launch too (if you don't already have it open).

Press Return to continue…
EOF

read -r

open "$SCRIPT_DIR/BubblePop"
open -a Xcode 2>/dev/null || echo "⚠ Xcode not found — install it from the App Store first."

cat <<'EOF'

╔══════════════════════════════════════════════════════════════════╗
║  Files to drag into your new Xcode project:                       ║
╚══════════════════════════════════════════════════════════════════╝
EOF
ls -1 "$SCRIPT_DIR/BubblePop/"
echo
echo "Full README with details: open $SCRIPT_DIR/README.md"
echo
echo "Press Return to close this window."
read -r
