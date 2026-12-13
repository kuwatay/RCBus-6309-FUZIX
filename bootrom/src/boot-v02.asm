; RCBus-6309 FUZIX Boot ROM v0.1, HD63C09E in 6809 mode
; Hardware constants and ATA polling follow the diagnostic ROM v1.0.
UART_DATA equ $FEC0
UART_IER  equ $FEC1
UART_FCR  equ $FEC2
UART_LCR  equ $FEC3
UART_MCR  equ $FEC4
UART_LSR  equ $FEC5
MMU0      equ $FE78
MMU1      equ $FE79
MMU2      equ $FE7A
MMU3      equ $FE7B
MMU_EN    equ $FE7C
VDP_CTRL  equ $FE99
IDE_DATA  equ $FE10
IDE_ERR   equ $FE11
IDE_COUNT equ $FE12
IDE_L0    equ $FE13
IDE_L1    equ $FE14
IDE_L2    equ $FE15
IDE_HEAD  equ $FE16
IDE_STAT  equ $FE17
; Window 0 maps scratch RAM $24 until the final stackless trampoline.
LBA       equ $0100
BANK      equ $0101
MODE      equ $0102
WAITMODE  equ $0103
LASTSTAT  equ $0104
STAGE     equ $0105
IDBUF     equ $1000
        org $C000
reset:
        orcc #$50
        lda #$24
        sta MMU0
        lda #$20
        sta MMU1
        lda #$22
        sta MMU2
        clra
        sta MMU3
        lda #1
        sta MMU_EN
        lds #$4000
        clra
        tfr a,dp
        ; Initialise UART A at 115200 8N1; disable UART B IRQ.
        lda #3
        sta UART_LCR
        sta $FECB
        clra
        sta UART_IER
        sta $FEC9
        lda #$83
        sta UART_LCR
        lda #1
        sta UART_DATA
        clra
        sta UART_IER
        lda #3
        sta UART_LCR
        sta UART_MCR
        lda #7
        sta UART_FCR
        ; Disable VDP IRQ even after a warm CPU reset. No display needed.
        lda VDP_CTRL
        lda #$80
        sta VDP_CTRL
        jsr vdp_delay
        lda #$81
        sta VDP_CTRL
        jsr vdp_delay
        lda VDP_CTRL
        ldx #banner
        jsr print
        clr LBA
        clr LASTSTAT
        lda #1
        sta STAGE
        jsr cf_ready
        lbne fail
        lda #$E0
        sta IDE_HEAD
        jsr cf_delay
        jsr cf_ready
        lbne fail
        lda #2
        sta STAGE
        lda #1
        sta IDE_ERR
        lda #$EF
        sta IDE_STAT
        jsr cf_delay
        jsr cf_idle
        lbne fail
        lda #3
        sta STAGE
        lda #$EC
        sta IDE_STAT
        jsr cf_delay
        jsr cf_drq
        lbne fail
        ldx #IDBUF
        ldy #512
identify_loop:
        lda IDE_DATA
        sta ,x+
        leay -1,y
        bne identify_loop
        jsr cf_delay
        jsr cf_idle
        lbne fail
        lda #4
        sta STAGE
        lda IDBUF+99        ; IDENTIFY word 49 bit 9
        bita #2
        lbeq fail
        ; ATA words 60-61, little endian sector count; need >=106.
        lda IDBUF+123
        ora IDBUF+122
        ora IDBUF+121
        bne capacity_ok
        lda IDBUF+120
        cmpa #106
        lblo fail
capacity_ok:
        ldx #cf_ok
        jsr print
        clr MODE
        jsr transfer_pass
        ldx #load_ok
        jsr print
        lda #1
        sta MODE
        jsr transfer_pass
        ldx #verify_ok
        jsr print
        lda #$20
        sta MMU1
        lda #7
        sta STAGE
        ldd $4000
        cmpd #$6809
        lbne fail
        ; Copy a position-independent first half / absolute second half
        ; into Bank $23 offset $1000, beyond the packed kernel image.
        lda #$23
        sta MMU1
        ldx #stub_start
        ldy #$5000
copy_stub:
        lda ,x+
        sta ,y+
        cmpx #stub_end
        bne copy_stub
        ldx #stub_start
        ldy #$5000
        lda #8
        sta STAGE
check_stub:
        lda ,x+
        cmpa ,y+
        lbne fail
        cmpx #stub_end
        bne check_stub
        ldx #prompt
        jsr print
        ldx #launch
        jsr print
wait_tx:
        lda UART_LSR
        bita #$40
        beq wait_tx
        orcc #$50
        jmp $5000

; Two passes over LBA 2..105. Window 1 maps target RAM bank;
; X tracks destination, Y counts bytes, U is ATA timeout counter.
transfer_pass:
        lda #2
        sta LBA
        lda #$20
        sta BANK
        sta MMU1
        ldx #$4000
next_sector:
        lda #5
        sta STAGE
        jsr cf_ready
        lbne fail
        lda #$E0
        sta IDE_HEAD
        jsr cf_delay
        lda #1
        sta IDE_COUNT
        lda LBA
        sta IDE_L0
        clra
        sta IDE_L1
        sta IDE_L2
        lda #$20
        sta IDE_STAT
        jsr cf_delay
        jsr cf_drq
        lbne fail
        lda MODE
        bne compare_sector
        ldy #512
read_loop:
        lda IDE_DATA
        sta ,x+
        leay -1,y
        bne read_loop
        bra sector_done
compare_sector:
        lda #6
        sta STAGE
        ldy #512
compare_loop:
        lda IDE_DATA
        cmpa ,x+
        lbne fail
        leay -1,y
        bne compare_loop
sector_done:
        lda #5
        sta STAGE
        jsr cf_delay
        jsr cf_idle
        lbne fail
        inc LBA
        lda LBA
        cmpa #106
        beq pass_done
        cmpx #$8000
        bne next_sector
        inc BANK
        lda BANK
        sta MMU1
        lda #$2E
        jsr putc
        ldx #$4000
        lbra next_sector
pass_done:
        lda #$2E
        jsr putc
        rts

; A=0 success, A=1 failure, X/Y preserved, U/B clobbered.
; Ready permits a stale ERR before issuing a command (as in diag v1.0).
cf_ready:
        lda #2
        bra cf_wait
cf_idle:
        clra
        bra cf_wait
cf_drq:
        lda #8
cf_wait:
        sta WAITMODE
        ldu #$FFFF
cf_poll:
        ldb IDE_STAT
        stb LASTSTAT
        cmpb #$FF
        beq cf_bad
        cmpb #0
        beq cf_bad
        bitb #$80
        bne cf_next
        bitb #$20
        bne cf_bad
        bitb #1
        beq cf_noerr
        lda WAITMODE
        cmpa #2
        bne cf_bad
cf_noerr:
        bitb #$40
        beq cf_next
        bitb #8
        beq cf_nodrq
        lda WAITMODE
        cmpa #8
        beq cf_good
        bra cf_next
cf_nodrq:
        lda WAITMODE
        cmpa #8
        bne cf_good
cf_next:
        leau -1,u
        cmpu #0
        bne cf_poll
cf_bad:
        lda #1
        rts
cf_good:
        clra
        rts
cf_delay:
        ldb IDE_STAT
        ldb IDE_STAT
        ldb IDE_STAT
        ldb IDE_STAT
        rts
vdp_delay:
        ldy #32
vdp_wait:
        leay -1,y
        bne vdp_wait
        rts
putc:
        ldb UART_LSR
        bitb #$20
        beq putc
        sta UART_DATA
        rts
print:
        lda ,x+
        beq print_done
        jsr putc
        bra print
print_done:
        rts
hex8:
        pshs a
        lsra
        lsra
        lsra
        lsra
        jsr nibble
        puls a
        anda #15
nibble:
        adda #$30
        cmpa #$39
        bls hex_emit
        adda #7
hex_emit:
        jmp putc
fail:
        ldx #fail_msg
        jsr print
        lda STAGE
        jsr hex8
        ldx #lba_msg
        jsr print
        lda LBA
        jsr hex8
        ldx #stat_msg
        jsr print
        lda LASTSTAT
        jsr hex8
        ldx #err_msg
        jsr print
        lda IDE_ERR
        jsr hex8
        ldx #halt_msg
        jsr print
trap:
        orcc #$50
        bra trap

stub_start:
        lda #$23
        sta MMU3
        jmp $D000+(stub_upper-stub_start)
stub_upper:
        ; Now executing in the upper RAM window. No stack accesses.
        lda #$20
        sta MMU0
        lda #$21
        sta MMU1
        lda #$22
        sta MMU2
        jmp $0002
stub_end:

banner: fcc "RCBus-6309 FUZIX Boot v0.2"
        fcb 13,10,0
cf_ok:  fcc "CF 8-bit LBA28 OK. Load: "
        fcb 0
load_ok: fcb 13,10
        fcc "LOAD OK. Verify: "
        fcb 0
verify_ok: fcb 13,10
        fcc "VERIFY OK (53248 bytes)"
        fcb 13,10,0
prompt: fcc "MAGIC 6809 OK. Stub OK."
        fcb 0
launch: fcb 13,10
        fcc "Starting FUZIX..."
        fcb 13,10,0
fail_msg: fcb 13,10
        fcc "FAIL stage="
        fcb 0
lba_msg: fcc " LBA="
        fcb 0
stat_msg: fcc " status="
        fcb 0
err_msg: fcc " error="
        fcb 0
halt_msg: fcb 13,10
        fcc "Stopped. Reset to retry."
        fcb 13,10,0
; Explicit padding: no executable code in the I/O hole $FE00-$FEFF.
        fill $FF,$FFF0-*
        fdb trap,trap,trap,trap,trap,trap,trap,reset
        end reset
