; =============================================================================
; DEVIL-MONARCH TINY x86 BOOTLOADER (16-Bit Real Mode, 512 Bytes)
; Author: Avinaba Maity (github.com/devil-monarch)
; =============================================================================
; Build & Run Instructions (Linux / WSL / macOS):
;   1. Install NASM & QEMU:  sudo apt install nasm qemu-system-x86
;   2. Assemble raw binary:  nasm -f bin boot.asm -o boot.bin
;   3. Boot in QEMU VM:      qemu-system-i386 -fda boot.bin
; =============================================================================

[BITS 16]                       ; 16-bit x86 Real Mode (BIOS handoff state)
[ORG 0x7C00]                    ; BIOS loads the 512-byte boot sector at 0x7C00

start:
cli                         ; Disable hardware interrupts while setting stack
xor ax, ax                  ; Zero AX (cheaper than mov ax, 0)
mov ds, ax                  ; Data Segment  = 0x0000
mov es, ax                  ; Extra Segment = 0x0000
mov ss, ax                  ; Stack Segment = 0x0000
mov sp, 0x7C00              ; Stack grows downward safely below bootloader
sti                         ; Re-enable interrupts

; Clear VGA text screen (BIOS INT 0x10, AH=0x00, AL=0x03 -> 80x25 Color Text)
mov ax, 0x0003
int 0x10

; Print custom crimson-themed boot banner using BIOS teletype
mov si, banner_msg
call print_string

mov si, status_msg
call print_string


halt_loop:
hlt                         ; Put CPU in low-power halt state until next IRQ
jmp halt_loop               ; Infinite safety loop

; -----------------------------------------------------------------------------
; print_string: Prints null-terminated ASCII string pointed to by DS:SI
; -----------------------------------------------------------------------------
print_string:
mov ah, 0x0E                ; BIOS Teletype Output function
mov bh, 0x00                ; Display page 0
mov bl, 0x0C                ; Light Red attribute (in graphics modes)
.next_char:
lodsb                       ; Load byte [DS:SI] into AL and increment SI
test al, al                 ; Check for null terminator (0x00)
jz .done                    ; If zero, return to caller
int 0x10                    ; Invoke BIOS video interrupt
jmp .next_char
.done:
ret

; -----------------------------------------------------------------------------
; Bootloader Data Section
; -----------------------------------------------------------------------------
banner_msg:
db "", 0x0D, 0x0A
db "  DEVIL-MONARCH OS // x86 BOOTLOADER v1.0 ", 0x0D, 0x0A
db "  Crafted by Avinaba Maity (B.Tech CSE)   ", 0x0D, 0x0A
db "", 0x0D, 0x0A, 0x0D, 0x0A, 0

status_msg:
db "[OK] 16-bit Real Mode initialized at 0x7C00", 0x0D, 0x0A
db "[OK] Stack pointer aligned & BIOS INT 0x10 active", 0x0D, 0x0A
db "[--] CPU halted cleanly. Ready for Stage-2 kernel.", 0x0D, 0x0A, 0

; -----------------------------------------------------------------------------
; Pad remaining bytes up to 510 with zeroes and append mandatory BIOS signature
; -----------------------------------------------------------------------------
times 510 - ($-$$) db 0       ; Fill unused boot sector bytes
dw 0xAA55                       ; Little-endian magic boot signature (55 AA)
