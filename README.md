# Tiny x86 Bootloader (512 Bytes)

A minimal 16-bit x86 real-mode bootloader written in NASM Assembly. When loaded by the BIOS at physical address `0x7C00`, it initializes CPU segment registers and the stack, resets VGA 80×25 text mode via BIOS interrupt `INT 0x10`, prints a custom boot banner, and halts the processor cleanly.

## What It Demonstrates
- **16-bit Real Mode & BIOS Handoff:** `[BITS 16]` and `[ORG 0x7C00]` memory layout.
- **Safe Stack & Segment Setup:** Disabling interrupts (`cli`), zeroing `DS/ES/SS`, aligning `SP`, and re-enabling (`sti`).
- **Hardware Interrupts:** Using `INT 0x10` (`AH=0x0E` teletype output) and `lodsb` string traversal.
- **Boot Sector Signature:** Zero-padding to 510 bytes and appending the mandatory `0xAA55` magic signature.

## Build & Run (QEMU)

### Linux / WSL (Ubuntu/Debian)
```bash
sudo apt update && sudo apt install -y nasm qemu-system-x86
nasm -f bin boot.asm -o boot.bin
qemu-system-i386 -fda boot.bin
