; RCBus-6809E Diagnostic ROM v1.0
; 6809 mode; stackless RAM tests, then stack and dual UART monitor
UART_THR equ $FEC0
UART_DLL equ $FEC0
UART_DLM equ $FEC1
UART_IER equ $FEC1
UART_FCR equ $FEC2
UART_LCR equ $FEC3
UART_MCR equ $FEC4
UART_LSR equ $FEC5

MMU0 equ $FE78
MMU1 equ $FE79
MMU2 equ $FE7A
MMU3 equ $FE7B
MMU_EN equ $FE7C

        org $C000
RESET:
        orcc #$50
        lda #$03
        sta UART_LCR
        lda #$00
        sta UART_IER
        lda #$83
        sta UART_LCR
        lda #$01
        sta UART_DLL
        lda #$00
        sta UART_DLM
        lda #$03
        sta UART_LCR
        lda #$07
        sta UART_FCR
        lda #$03
        sta UART_MCR
        ldx #BOOT
        ldy #BOOT_RET
        jmp PRINT
BOOT_RET:
        lda #$20
        sta MMU0
        lda #$21
        sta MMU1
        lda #$22
        sta MMU2
        lda #$00
        sta MMU3
        ldx #BEFORE
        ldy #BEFORE_RET
        jmp PRINT
BEFORE_RET:
        lda #$01
        sta MMU_EN
        ldx #AFTER
        ldy #AFTER_RET
        jmp PRINT
AFTER_RET:
RAM_TEST:
        ldx #BANK0
        ldy #BANK0_RET
        jmp PRINT
BANK0_RET:
        lda #$55
        ldx #$0000
B0P0_WRITE:
        sta ,x+
        cmpx #$4000
        bne B0P0_WRITE
        ldx #$0000
B0P0_READ:
        cmpa ,x+
        beq B0P0_MATCH
        jmp FAIL
B0P0_MATCH:
        cmpx #$4000
        bne B0P0_READ
        lda #$AA
        ldx #$0000
B0P1_WRITE:
        sta ,x+
        cmpx #$4000
        bne B0P1_WRITE
        ldx #$0000
B0P1_READ:
        cmpa ,x+
        beq B0P1_MATCH
        jmp FAIL
B0P1_MATCH:
        cmpx #$4000
        bne B0P1_READ
        lda #$00
        ldx #$0000
B0P2_WRITE:
        sta ,x+
        cmpx #$4000
        bne B0P2_WRITE
        ldx #$0000
B0P2_READ:
        cmpa ,x+
        beq B0P2_MATCH
        jmp FAIL
B0P2_MATCH:
        cmpx #$4000
        bne B0P2_READ
        lda #$FF
        ldx #$0000
B0P3_WRITE:
        sta ,x+
        cmpx #$4000
        bne B0P3_WRITE
        ldx #$0000
B0P3_READ:
        cmpa ,x+
        beq B0P3_MATCH
        jmp FAIL
B0P3_MATCH:
        cmpx #$4000
        bne B0P3_READ
        ldx #PASS0
        ldy #PASS0_RET
        jmp PRINT
PASS0_RET:
        ldx #BANK1
        ldy #BANK1_RET
        jmp PRINT
BANK1_RET:
        lda #$55
        ldx #$4000
B1P0_WRITE:
        sta ,x+
        cmpx #$8000
        bne B1P0_WRITE
        ldx #$4000
B1P0_READ:
        cmpa ,x+
        beq B1P0_MATCH
        jmp FAIL
B1P0_MATCH:
        cmpx #$8000
        bne B1P0_READ
        lda #$AA
        ldx #$4000
B1P1_WRITE:
        sta ,x+
        cmpx #$8000
        bne B1P1_WRITE
        ldx #$4000
B1P1_READ:
        cmpa ,x+
        beq B1P1_MATCH
        jmp FAIL
B1P1_MATCH:
        cmpx #$8000
        bne B1P1_READ
        lda #$00
        ldx #$4000
B1P2_WRITE:
        sta ,x+
        cmpx #$8000
        bne B1P2_WRITE
        ldx #$4000
B1P2_READ:
        cmpa ,x+
        beq B1P2_MATCH
        jmp FAIL
B1P2_MATCH:
        cmpx #$8000
        bne B1P2_READ
        lda #$FF
        ldx #$4000
B1P3_WRITE:
        sta ,x+
        cmpx #$8000
        bne B1P3_WRITE
        ldx #$4000
B1P3_READ:
        cmpa ,x+
        beq B1P3_MATCH
        jmp FAIL
B1P3_MATCH:
        cmpx #$8000
        bne B1P3_READ
        ldx #PASS1
        ldy #PASS1_RET
        jmp PRINT
PASS1_RET:
        ldx #BANK2
        ldy #BANK2_RET
        jmp PRINT
BANK2_RET:
        lda #$55
        ldx #$8000
B2P0_WRITE:
        sta ,x+
        cmpx #$C000
        bne B2P0_WRITE
        ldx #$8000
B2P0_READ:
        cmpa ,x+
        beq B2P0_MATCH
        jmp FAIL
B2P0_MATCH:
        cmpx #$C000
        bne B2P0_READ
        lda #$AA
        ldx #$8000
B2P1_WRITE:
        sta ,x+
        cmpx #$C000
        bne B2P1_WRITE
        ldx #$8000
B2P1_READ:
        cmpa ,x+
        beq B2P1_MATCH
        jmp FAIL
B2P1_MATCH:
        cmpx #$C000
        bne B2P1_READ
        lda #$00
        ldx #$8000
B2P2_WRITE:
        sta ,x+
        cmpx #$C000
        bne B2P2_WRITE
        ldx #$8000
B2P2_READ:
        cmpa ,x+
        beq B2P2_MATCH
        jmp FAIL
B2P2_MATCH:
        cmpx #$C000
        bne B2P2_READ
        lda #$FF
        ldx #$8000
B2P3_WRITE:
        sta ,x+
        cmpx #$C000
        bne B2P3_WRITE
        ldx #$8000
B2P3_READ:
        cmpa ,x+
        beq B2P3_MATCH
        jmp FAIL
B2P3_MATCH:
        cmpx #$C000
        bne B2P3_READ
        ldx #PASS2
        ldy #PASS2_RET
        jmp PRINT
PASS2_RET:
        ldx #INDEP
        ldy #INDEP_RET
        jmp PRINT
INDEP_RET:
        lda #$31
        sta $0000
        lda #$C1
        sta $3FFF
        lda #$32
        sta $4000
        lda #$C2
        sta $7FFF
        lda #$33
        sta $8000
        lda #$C3
        sta $BFFF
        lda $0000
        cmpa #$31
        beq IND0_0
        jmp FAIL
IND0_0:
        lda $3FFF
        cmpa #$C1
        beq IND0_16383
        jmp FAIL
IND0_16383:
        lda $4000
        cmpa #$32
        beq IND1_0
        jmp FAIL
IND1_0:
        lda $7FFF
        cmpa #$C2
        beq IND1_16383
        jmp FAIL
IND1_16383:
        lda $8000
        cmpa #$33
        beq IND2_0
        jmp FAIL
IND2_0:
        lda $BFFF
        cmpa #$C3
        beq IND2_16383
        jmp FAIL
IND2_16383:
        ldx #SUCCESS
        ldy #SUCCESS_RET
        jmp PRINT
SUCCESS_RET:
        jmp STACK_TEST
FAIL:
        ldx #ERROR
        ldy #ERROR_RET
        jmp PRINT
ERROR_RET:
FAIL_HALT:
        bra FAIL_HALT
; Stack checks: no call or return until raw stack operations pass.
STACK_TEST:
        ldx #STACK_MSG
        ldy #STACK_START
        jmp PRINT
STACK_START:
        lds #$C000
        lda #$5A
        ldb #$A5
        ldx #$1234
        pshs d,x
        cmps #$BFFC
        bne STACK_BAD
        lda $BFFC
        cmpa #$5A
        bne STACK_BAD
        lda $BFFD
        cmpa #$A5
        bne STACK_BAD
        lda $BFFE
        cmpa #$12
        bne STACK_BAD
        lda $BFFF
        cmpa #$34
        bne STACK_BAD
        lda #0
        ldb #0
        ldx #0
        puls d,x
        cmpa #$5A
        bne STACK_BAD
        cmpb #$A5
        bne STACK_BAD
        cmpx #$1234
        bne STACK_BAD
        cmps #$C000
        bne STACK_BAD
        ldx #OK_MSG
        ldy #SUB_TEST
        jmp PRINT
STACK_BAD:
        jmp FAIL
SUB_TEST:
        ldx #SUB_MSG
        ldy #SUB_START
        jmp PRINT
SUB_START:
        lda #0
        sta V_VALID
        lds #$C000
        lda #$11
        jsr SUB1
        cmpa #$44
        bne STACK_BAD
        cmps #$C000
        bne STACK_BAD
        ldx #AUTO_OK
        ldy #MENU
        jmp PRINT
SUB1:
        adda #$11
        jsr SUB2
        adda #$11
        rts
SUB2:
        adda #$11
        rts
; Monitor dispatch uses jumps, never leaves a return address in RAM.
MENU:
        ldx #MENU_MSG
        ldy #PROMPT
        jmp PRINT
PROMPT:
        ldx #PROMPT_MSG
        ldy #COMMAND
        jmp PRINT
COMMAND:
        ldb UART_LSR
        bitb #$01
        beq COMMAND
        jsr Z_COMMAND
        cmpa #$31
        bne CMD2
        jmp RAM_TEST
CMD2:
        cmpa #$32
        bne CMD3
        jmp STACK_TEST
CMD3:
        cmpa #$33
        bne CMD4
        jmp SUB_TEST
CMD4:
        cmpa #$34
        bne CMD5
        jmp ECHO_A
CMD5:
        cmpa #$35
        bne CMD6
        jmp ECHO_B
CMD6:
        cmpa #$36
        bne CMD7
        jmp RAM_TEST
CMD7:
        cmpa #$37
        bne CMD8
        jmp FULL_TEST
CMD8:
        cmpa #$38
        bne CMD9
        jmp SIGN_TEST
CMD9:
        cmpa #$39
        bne CMD_A
        jmp WINDOW_TEST
CMD_A:
        cmpa #$41
        beq CMD_A_GO
        cmpa #$61
        bne CMD_B
CMD_A_GO:
        lda #0
        sta $0100
        jmp RAM_EXEC_TEST
CMD_B:
        cmpa #$42
        beq CMD_B_GO
        cmpa #$62
        bne CMD_CF
CMD_B_GO:
        lda #1
        sta $0100
        jmp RAM_EXEC_TEST
CMD_CF:
        cmpa #$43
        beq CMD_C_GO
        cmpa #$63
        bne CMD_D_CF
CMD_C_GO:
        jmp CF_STATUS
CMD_D_CF:
        cmpa #$44
        beq CMD_D_GO
        cmpa #$64
        bne CMD_E_CF
CMD_D_GO:
        jmp CF_IDENT
CMD_E_CF:
        cmpa #$45
        beq CMD_E_GO
        cmpa #$65
        bne CMD_F_CF
CMD_E_GO:
        jmp CF_READ
CMD_F_CF:
        cmpa #$46
        beq CMD_F_GO
        cmpa #$66
        bne CMD_G_CF
CMD_F_GO:
        jmp CF_MULTI
CMD_G_CF:
        cmpa #$47
        beq CMD_G_GO
        cmpa #$67
        bne CMDH
CMD_G_GO:
        jmp CF_WRITE
CMDH:
        cmpa #$48
        beq CMD_HELP
        cmpa #$68
        beq CMD_HELP
        jmp VDP_DISPATCH
CMD_HELP:
        jmp MENU
ECHO_A:
        ldx #ECHO_A_MSG
        ldy #A_LOOP
        jmp PRINT
A_LOOP:
        ldb UART_LSR
        bitb #1
        beq A_LOOP
        lda UART_THR
        cmpa #$1B
        beq A_EXIT
        jsr PUT_A
        bra A_LOOP
A_EXIT:
        jmp MENU
PUT_A:
        ldb UART_LSR
        bitb #$20
        beq PUT_A
        sta UART_THR
        rts
ECHO_B:
        ; Initialise B only on demand. A remains the monitor console.
        lda #$03
        sta $FECB
        lda #0
        sta $FEC9
        lda #$83
        sta $FECB
        lda #1
        sta $FEC8
        lda #0
        sta $FEC9
        lda #3
        sta $FECB
        lda #7
        sta $FECA
        lda #3
        sta $FECC
        ldx #ECHO_B_MSG
        ldy #B_LOOP
        jmp PRINT
B_LOOP:
        ; ESC on A or B exits; do not block A if B is absent.
        ldb UART_LSR
        bitb #1
        beq B_POLL
        lda UART_THR
        cmpa #$1B
        beq B_EXIT
B_POLL:
        ldb $FECD
        bitb #1
        beq B_LOOP
        lda $FEC8
        cmpa #$1B
        beq B_EXIT
B_WAIT:
        ldb $FECD
        bitb #$20
        bne B_SEND
        ldb UART_LSR
        bitb #1
        beq B_WAIT
        ldb UART_THR
        cmpb #$1B
        beq B_EXIT
        bra B_WAIT
B_SEND:
        sta $FEC8
        bra B_LOOP
B_EXIT:
        jmp MENU
PRINT:
        lda ,x+
        beq PRINT_DONE
WAIT_TX:
        ldb UART_LSR
        bitb #$20
        beq WAIT_TX
        sta UART_THR
        bra PRINT
PRINT_DONE:
        jmp ,y
FULL_TEST:
        ldx #FULL_HEAD
        jsr R_PRINT
        ldu #$20
FULL_LOOP:
        tfr u,d
        stb MMU0
        ldy #FULL_PAGE_DONE
        jmp PAGE_TEST
FULL_PAGE_DONE:
        ldx #FULL_PAGE_MSG
        jsr R_PRINT
        tfr u,d
        tfr b,a
        jsr CF_HEX
        ldx #FULL_PAGE_OK
        jsr R_PRINT
        leau 1,u
        cmpu #$40
        bne FULL_LOOP
        jmp FULL_SIGNATURE
PAGE_TEST:
        lda #$55
        ldx #$0000
FIX0W:
        sta ,x+
        cmpx #$4000
        bne FIX0W
        ldx #$0000
FIX0R:
        cmpa ,x+
        beq FIX0OK
        jmp EXT_FAIL
FIX0OK:
        cmpx #$4000
        bne FIX0R
        lda #$AA
        ldx #$0000
FIX1W:
        sta ,x+
        cmpx #$4000
        bne FIX1W
        ldx #$0000
FIX1R:
        cmpa ,x+
        beq FIX1OK
        jmp EXT_FAIL
FIX1OK:
        cmpx #$4000
        bne FIX1R
        lda #$00
        ldx #$0000
FIX2W:
        sta ,x+
        cmpx #$4000
        bne FIX2W
        ldx #$0000
FIX2R:
        cmpa ,x+
        beq FIX2OK
        jmp EXT_FAIL
FIX2OK:
        cmpx #$4000
        bne FIX2R
        lda #$FF
        ldx #$0000
FIX3W:
        sta ,x+
        cmpx #$4000
        bne FIX3W
        ldx #$0000
FIX3R:
        cmpa ,x+
        beq FIX3OK
        jmp EXT_FAIL
FIX3OK:
        cmpx #$4000
        bne FIX3R
        ldx #0
ADDR_aW:
        tfr x,d
        sta ,x+
        cmpx #$4000
        bne ADDR_aW
        ldx #0
ADDR_aR:
        tfr x,d
        cmpa ,x+
        beq ADDR_aOK
        jmp EXT_FAIL
ADDR_aOK:
        cmpx #$4000
        bne ADDR_aR
        ldx #0
ADDR_bW:
        tfr x,d
        stb ,x+
        cmpx #$4000
        bne ADDR_bW
        ldx #0
ADDR_bR:
        tfr x,d
        cmpb ,x+
        beq ADDR_bOK
        jmp EXT_FAIL
ADDR_bOK:
        cmpx #$4000
        bne ADDR_bR
        jmp ,y
FULL_SIGNATURE:
        ldu #7
        jmp SIGN_START
SIGN_TEST:
        ldu #8
        jmp SIGN_START
WINDOW_TEST:
        ldu #9
SIGN_START:
        ldx #SIGN_HEAD
        ldy #SIGN_WRITE
        jmp PRINT
SIGN_WRITE:
        lda #$20
        sta MMU0
        lda #$20
        sta $0000
        lda #$75
        sta $2000
        lda #$8A
        sta $3DFF
        lda #$DF
        sta $3FFF
        lda #$21
        sta MMU0
        lda #$21
        sta $0000
        lda #$74
        sta $2000
        lda #$8B
        sta $3DFF
        lda #$DE
        sta $3FFF
        lda #$22
        sta MMU0
        lda #$22
        sta $0000
        lda #$77
        sta $2000
        lda #$88
        sta $3DFF
        lda #$DD
        sta $3FFF
        lda #$23
        sta MMU0
        lda #$23
        sta $0000
        lda #$76
        sta $2000
        lda #$89
        sta $3DFF
        lda #$DC
        sta $3FFF
        lda #$24
        sta MMU0
        lda #$24
        sta $0000
        lda #$71
        sta $2000
        lda #$8E
        sta $3DFF
        lda #$DB
        sta $3FFF
        lda #$25
        sta MMU0
        lda #$25
        sta $0000
        lda #$70
        sta $2000
        lda #$8F
        sta $3DFF
        lda #$DA
        sta $3FFF
        lda #$26
        sta MMU0
        lda #$26
        sta $0000
        lda #$73
        sta $2000
        lda #$8C
        sta $3DFF
        lda #$D9
        sta $3FFF
        lda #$27
        sta MMU0
        lda #$27
        sta $0000
        lda #$72
        sta $2000
        lda #$8D
        sta $3DFF
        lda #$D8
        sta $3FFF
        lda #$28
        sta MMU0
        lda #$28
        sta $0000
        lda #$7D
        sta $2000
        lda #$82
        sta $3DFF
        lda #$D7
        sta $3FFF
        lda #$29
        sta MMU0
        lda #$29
        sta $0000
        lda #$7C
        sta $2000
        lda #$83
        sta $3DFF
        lda #$D6
        sta $3FFF
        lda #$2A
        sta MMU0
        lda #$2A
        sta $0000
        lda #$7F
        sta $2000
        lda #$80
        sta $3DFF
        lda #$D5
        sta $3FFF
        lda #$2B
        sta MMU0
        lda #$2B
        sta $0000
        lda #$7E
        sta $2000
        lda #$81
        sta $3DFF
        lda #$D4
        sta $3FFF
        lda #$2C
        sta MMU0
        lda #$2C
        sta $0000
        lda #$79
        sta $2000
        lda #$86
        sta $3DFF
        lda #$D3
        sta $3FFF
        lda #$2D
        sta MMU0
        lda #$2D
        sta $0000
        lda #$78
        sta $2000
        lda #$87
        sta $3DFF
        lda #$D2
        sta $3FFF
        lda #$2E
        sta MMU0
        lda #$2E
        sta $0000
        lda #$7B
        sta $2000
        lda #$84
        sta $3DFF
        lda #$D1
        sta $3FFF
        lda #$2F
        sta MMU0
        lda #$2F
        sta $0000
        lda #$7A
        sta $2000
        lda #$85
        sta $3DFF
        lda #$D0
        sta $3FFF
        lda #$30
        sta MMU0
        lda #$30
        sta $0000
        lda #$65
        sta $2000
        lda #$9A
        sta $3DFF
        lda #$CF
        sta $3FFF
        lda #$31
        sta MMU0
        lda #$31
        sta $0000
        lda #$64
        sta $2000
        lda #$9B
        sta $3DFF
        lda #$CE
        sta $3FFF
        lda #$32
        sta MMU0
        lda #$32
        sta $0000
        lda #$67
        sta $2000
        lda #$98
        sta $3DFF
        lda #$CD
        sta $3FFF
        lda #$33
        sta MMU0
        lda #$33
        sta $0000
        lda #$66
        sta $2000
        lda #$99
        sta $3DFF
        lda #$CC
        sta $3FFF
        lda #$34
        sta MMU0
        lda #$34
        sta $0000
        lda #$61
        sta $2000
        lda #$9E
        sta $3DFF
        lda #$CB
        sta $3FFF
        lda #$35
        sta MMU0
        lda #$35
        sta $0000
        lda #$60
        sta $2000
        lda #$9F
        sta $3DFF
        lda #$CA
        sta $3FFF
        lda #$36
        sta MMU0
        lda #$36
        sta $0000
        lda #$63
        sta $2000
        lda #$9C
        sta $3DFF
        lda #$C9
        sta $3FFF
        lda #$37
        sta MMU0
        lda #$37
        sta $0000
        lda #$62
        sta $2000
        lda #$9D
        sta $3DFF
        lda #$C8
        sta $3FFF
        lda #$38
        sta MMU0
        lda #$38
        sta $0000
        lda #$6D
        sta $2000
        lda #$92
        sta $3DFF
        lda #$C7
        sta $3FFF
        lda #$39
        sta MMU0
        lda #$39
        sta $0000
        lda #$6C
        sta $2000
        lda #$93
        sta $3DFF
        lda #$C6
        sta $3FFF
        lda #$3A
        sta MMU0
        lda #$3A
        sta $0000
        lda #$6F
        sta $2000
        lda #$90
        sta $3DFF
        lda #$C5
        sta $3FFF
        lda #$3B
        sta MMU0
        lda #$3B
        sta $0000
        lda #$6E
        sta $2000
        lda #$91
        sta $3DFF
        lda #$C4
        sta $3FFF
        lda #$3C
        sta MMU0
        lda #$3C
        sta $0000
        lda #$69
        sta $2000
        lda #$96
        sta $3DFF
        lda #$C3
        sta $3FFF
        lda #$3D
        sta MMU0
        lda #$3D
        sta $0000
        lda #$68
        sta $2000
        lda #$97
        sta $3DFF
        lda #$C2
        sta $3FFF
        lda #$3E
        sta MMU0
        lda #$3E
        sta $0000
        lda #$6B
        sta $2000
        lda #$94
        sta $3DFF
        lda #$C1
        sta $3FFF
        lda #$3F
        sta MMU0
        lda #$3F
        sta $0000
        lda #$6A
        sta $2000
        lda #$95
        sta $3DFF
        lda #$C0
        sta $3FFF
        ldx #SIGN_VERIFY_MSG
        ldy #SIGN_VERIFY
        jmp PRINT
SIGN_VERIFY:
        lda #$20
        sta MMU0
        lda $0000
        cmpa #$20
        beq SIG_20_0
        jmp EXT_FAIL
SIG_20_0:
        lda $2000
        cmpa #$75
        beq SIG_20_1
        jmp EXT_FAIL
SIG_20_1:
        lda $3DFF
        cmpa #$8A
        beq SIG_20_2
        jmp EXT_FAIL
SIG_20_2:
        lda $3FFF
        cmpa #$DF
        beq SIG_20_3
        jmp EXT_FAIL
SIG_20_3:
        lda #$21
        sta MMU0
        lda $0000
        cmpa #$21
        beq SIG_21_0
        jmp EXT_FAIL
SIG_21_0:
        lda $2000
        cmpa #$74
        beq SIG_21_1
        jmp EXT_FAIL
SIG_21_1:
        lda $3DFF
        cmpa #$8B
        beq SIG_21_2
        jmp EXT_FAIL
SIG_21_2:
        lda $3FFF
        cmpa #$DE
        beq SIG_21_3
        jmp EXT_FAIL
SIG_21_3:
        lda #$22
        sta MMU0
        lda $0000
        cmpa #$22
        beq SIG_22_0
        jmp EXT_FAIL
SIG_22_0:
        lda $2000
        cmpa #$77
        beq SIG_22_1
        jmp EXT_FAIL
SIG_22_1:
        lda $3DFF
        cmpa #$88
        beq SIG_22_2
        jmp EXT_FAIL
SIG_22_2:
        lda $3FFF
        cmpa #$DD
        beq SIG_22_3
        jmp EXT_FAIL
SIG_22_3:
        lda #$23
        sta MMU0
        lda $0000
        cmpa #$23
        beq SIG_23_0
        jmp EXT_FAIL
SIG_23_0:
        lda $2000
        cmpa #$76
        beq SIG_23_1
        jmp EXT_FAIL
SIG_23_1:
        lda $3DFF
        cmpa #$89
        beq SIG_23_2
        jmp EXT_FAIL
SIG_23_2:
        lda $3FFF
        cmpa #$DC
        beq SIG_23_3
        jmp EXT_FAIL
SIG_23_3:
        lda #$24
        sta MMU0
        lda $0000
        cmpa #$24
        beq SIG_24_0
        jmp EXT_FAIL
SIG_24_0:
        lda $2000
        cmpa #$71
        beq SIG_24_1
        jmp EXT_FAIL
SIG_24_1:
        lda $3DFF
        cmpa #$8E
        beq SIG_24_2
        jmp EXT_FAIL
SIG_24_2:
        lda $3FFF
        cmpa #$DB
        beq SIG_24_3
        jmp EXT_FAIL
SIG_24_3:
        lda #$25
        sta MMU0
        lda $0000
        cmpa #$25
        beq SIG_25_0
        jmp EXT_FAIL
SIG_25_0:
        lda $2000
        cmpa #$70
        beq SIG_25_1
        jmp EXT_FAIL
SIG_25_1:
        lda $3DFF
        cmpa #$8F
        beq SIG_25_2
        jmp EXT_FAIL
SIG_25_2:
        lda $3FFF
        cmpa #$DA
        beq SIG_25_3
        jmp EXT_FAIL
SIG_25_3:
        lda #$26
        sta MMU0
        lda $0000
        cmpa #$26
        beq SIG_26_0
        jmp EXT_FAIL
SIG_26_0:
        lda $2000
        cmpa #$73
        beq SIG_26_1
        jmp EXT_FAIL
SIG_26_1:
        lda $3DFF
        cmpa #$8C
        beq SIG_26_2
        jmp EXT_FAIL
SIG_26_2:
        lda $3FFF
        cmpa #$D9
        beq SIG_26_3
        jmp EXT_FAIL
SIG_26_3:
        lda #$27
        sta MMU0
        lda $0000
        cmpa #$27
        beq SIG_27_0
        jmp EXT_FAIL
SIG_27_0:
        lda $2000
        cmpa #$72
        beq SIG_27_1
        jmp EXT_FAIL
SIG_27_1:
        lda $3DFF
        cmpa #$8D
        beq SIG_27_2
        jmp EXT_FAIL
SIG_27_2:
        lda $3FFF
        cmpa #$D8
        beq SIG_27_3
        jmp EXT_FAIL
SIG_27_3:
        lda #$28
        sta MMU0
        lda $0000
        cmpa #$28
        beq SIG_28_0
        jmp EXT_FAIL
SIG_28_0:
        lda $2000
        cmpa #$7D
        beq SIG_28_1
        jmp EXT_FAIL
SIG_28_1:
        lda $3DFF
        cmpa #$82
        beq SIG_28_2
        jmp EXT_FAIL
SIG_28_2:
        lda $3FFF
        cmpa #$D7
        beq SIG_28_3
        jmp EXT_FAIL
SIG_28_3:
        lda #$29
        sta MMU0
        lda $0000
        cmpa #$29
        beq SIG_29_0
        jmp EXT_FAIL
SIG_29_0:
        lda $2000
        cmpa #$7C
        beq SIG_29_1
        jmp EXT_FAIL
SIG_29_1:
        lda $3DFF
        cmpa #$83
        beq SIG_29_2
        jmp EXT_FAIL
SIG_29_2:
        lda $3FFF
        cmpa #$D6
        beq SIG_29_3
        jmp EXT_FAIL
SIG_29_3:
        lda #$2A
        sta MMU0
        lda $0000
        cmpa #$2A
        beq SIG_2A_0
        jmp EXT_FAIL
SIG_2A_0:
        lda $2000
        cmpa #$7F
        beq SIG_2A_1
        jmp EXT_FAIL
SIG_2A_1:
        lda $3DFF
        cmpa #$80
        beq SIG_2A_2
        jmp EXT_FAIL
SIG_2A_2:
        lda $3FFF
        cmpa #$D5
        beq SIG_2A_3
        jmp EXT_FAIL
SIG_2A_3:
        lda #$2B
        sta MMU0
        lda $0000
        cmpa #$2B
        beq SIG_2B_0
        jmp EXT_FAIL
SIG_2B_0:
        lda $2000
        cmpa #$7E
        beq SIG_2B_1
        jmp EXT_FAIL
SIG_2B_1:
        lda $3DFF
        cmpa #$81
        beq SIG_2B_2
        jmp EXT_FAIL
SIG_2B_2:
        lda $3FFF
        cmpa #$D4
        beq SIG_2B_3
        jmp EXT_FAIL
SIG_2B_3:
        lda #$2C
        sta MMU0
        lda $0000
        cmpa #$2C
        beq SIG_2C_0
        jmp EXT_FAIL
SIG_2C_0:
        lda $2000
        cmpa #$79
        beq SIG_2C_1
        jmp EXT_FAIL
SIG_2C_1:
        lda $3DFF
        cmpa #$86
        beq SIG_2C_2
        jmp EXT_FAIL
SIG_2C_2:
        lda $3FFF
        cmpa #$D3
        beq SIG_2C_3
        jmp EXT_FAIL
SIG_2C_3:
        lda #$2D
        sta MMU0
        lda $0000
        cmpa #$2D
        beq SIG_2D_0
        jmp EXT_FAIL
SIG_2D_0:
        lda $2000
        cmpa #$78
        beq SIG_2D_1
        jmp EXT_FAIL
SIG_2D_1:
        lda $3DFF
        cmpa #$87
        beq SIG_2D_2
        jmp EXT_FAIL
SIG_2D_2:
        lda $3FFF
        cmpa #$D2
        beq SIG_2D_3
        jmp EXT_FAIL
SIG_2D_3:
        lda #$2E
        sta MMU0
        lda $0000
        cmpa #$2E
        beq SIG_2E_0
        jmp EXT_FAIL
SIG_2E_0:
        lda $2000
        cmpa #$7B
        beq SIG_2E_1
        jmp EXT_FAIL
SIG_2E_1:
        lda $3DFF
        cmpa #$84
        beq SIG_2E_2
        jmp EXT_FAIL
SIG_2E_2:
        lda $3FFF
        cmpa #$D1
        beq SIG_2E_3
        jmp EXT_FAIL
SIG_2E_3:
        lda #$2F
        sta MMU0
        lda $0000
        cmpa #$2F
        beq SIG_2F_0
        jmp EXT_FAIL
SIG_2F_0:
        lda $2000
        cmpa #$7A
        beq SIG_2F_1
        jmp EXT_FAIL
SIG_2F_1:
        lda $3DFF
        cmpa #$85
        beq SIG_2F_2
        jmp EXT_FAIL
SIG_2F_2:
        lda $3FFF
        cmpa #$D0
        beq SIG_2F_3
        jmp EXT_FAIL
SIG_2F_3:
        lda #$30
        sta MMU0
        lda $0000
        cmpa #$30
        beq SIG_30_0
        jmp EXT_FAIL
SIG_30_0:
        lda $2000
        cmpa #$65
        beq SIG_30_1
        jmp EXT_FAIL
SIG_30_1:
        lda $3DFF
        cmpa #$9A
        beq SIG_30_2
        jmp EXT_FAIL
SIG_30_2:
        lda $3FFF
        cmpa #$CF
        beq SIG_30_3
        jmp EXT_FAIL
SIG_30_3:
        lda #$31
        sta MMU0
        lda $0000
        cmpa #$31
        beq SIG_31_0
        jmp EXT_FAIL
SIG_31_0:
        lda $2000
        cmpa #$64
        beq SIG_31_1
        jmp EXT_FAIL
SIG_31_1:
        lda $3DFF
        cmpa #$9B
        beq SIG_31_2
        jmp EXT_FAIL
SIG_31_2:
        lda $3FFF
        cmpa #$CE
        beq SIG_31_3
        jmp EXT_FAIL
SIG_31_3:
        lda #$32
        sta MMU0
        lda $0000
        cmpa #$32
        beq SIG_32_0
        jmp EXT_FAIL
SIG_32_0:
        lda $2000
        cmpa #$67
        beq SIG_32_1
        jmp EXT_FAIL
SIG_32_1:
        lda $3DFF
        cmpa #$98
        beq SIG_32_2
        jmp EXT_FAIL
SIG_32_2:
        lda $3FFF
        cmpa #$CD
        beq SIG_32_3
        jmp EXT_FAIL
SIG_32_3:
        lda #$33
        sta MMU0
        lda $0000
        cmpa #$33
        beq SIG_33_0
        jmp EXT_FAIL
SIG_33_0:
        lda $2000
        cmpa #$66
        beq SIG_33_1
        jmp EXT_FAIL
SIG_33_1:
        lda $3DFF
        cmpa #$99
        beq SIG_33_2
        jmp EXT_FAIL
SIG_33_2:
        lda $3FFF
        cmpa #$CC
        beq SIG_33_3
        jmp EXT_FAIL
SIG_33_3:
        lda #$34
        sta MMU0
        lda $0000
        cmpa #$34
        beq SIG_34_0
        jmp EXT_FAIL
SIG_34_0:
        lda $2000
        cmpa #$61
        beq SIG_34_1
        jmp EXT_FAIL
SIG_34_1:
        lda $3DFF
        cmpa #$9E
        beq SIG_34_2
        jmp EXT_FAIL
SIG_34_2:
        lda $3FFF
        cmpa #$CB
        beq SIG_34_3
        jmp EXT_FAIL
SIG_34_3:
        lda #$35
        sta MMU0
        lda $0000
        cmpa #$35
        beq SIG_35_0
        jmp EXT_FAIL
SIG_35_0:
        lda $2000
        cmpa #$60
        beq SIG_35_1
        jmp EXT_FAIL
SIG_35_1:
        lda $3DFF
        cmpa #$9F
        beq SIG_35_2
        jmp EXT_FAIL
SIG_35_2:
        lda $3FFF
        cmpa #$CA
        beq SIG_35_3
        jmp EXT_FAIL
SIG_35_3:
        lda #$36
        sta MMU0
        lda $0000
        cmpa #$36
        beq SIG_36_0
        jmp EXT_FAIL
SIG_36_0:
        lda $2000
        cmpa #$63
        beq SIG_36_1
        jmp EXT_FAIL
SIG_36_1:
        lda $3DFF
        cmpa #$9C
        beq SIG_36_2
        jmp EXT_FAIL
SIG_36_2:
        lda $3FFF
        cmpa #$C9
        beq SIG_36_3
        jmp EXT_FAIL
SIG_36_3:
        lda #$37
        sta MMU0
        lda $0000
        cmpa #$37
        beq SIG_37_0
        jmp EXT_FAIL
SIG_37_0:
        lda $2000
        cmpa #$62
        beq SIG_37_1
        jmp EXT_FAIL
SIG_37_1:
        lda $3DFF
        cmpa #$9D
        beq SIG_37_2
        jmp EXT_FAIL
SIG_37_2:
        lda $3FFF
        cmpa #$C8
        beq SIG_37_3
        jmp EXT_FAIL
SIG_37_3:
        lda #$38
        sta MMU0
        lda $0000
        cmpa #$38
        beq SIG_38_0
        jmp EXT_FAIL
SIG_38_0:
        lda $2000
        cmpa #$6D
        beq SIG_38_1
        jmp EXT_FAIL
SIG_38_1:
        lda $3DFF
        cmpa #$92
        beq SIG_38_2
        jmp EXT_FAIL
SIG_38_2:
        lda $3FFF
        cmpa #$C7
        beq SIG_38_3
        jmp EXT_FAIL
SIG_38_3:
        lda #$39
        sta MMU0
        lda $0000
        cmpa #$39
        beq SIG_39_0
        jmp EXT_FAIL
SIG_39_0:
        lda $2000
        cmpa #$6C
        beq SIG_39_1
        jmp EXT_FAIL
SIG_39_1:
        lda $3DFF
        cmpa #$93
        beq SIG_39_2
        jmp EXT_FAIL
SIG_39_2:
        lda $3FFF
        cmpa #$C6
        beq SIG_39_3
        jmp EXT_FAIL
SIG_39_3:
        lda #$3A
        sta MMU0
        lda $0000
        cmpa #$3A
        beq SIG_3A_0
        jmp EXT_FAIL
SIG_3A_0:
        lda $2000
        cmpa #$6F
        beq SIG_3A_1
        jmp EXT_FAIL
SIG_3A_1:
        lda $3DFF
        cmpa #$90
        beq SIG_3A_2
        jmp EXT_FAIL
SIG_3A_2:
        lda $3FFF
        cmpa #$C5
        beq SIG_3A_3
        jmp EXT_FAIL
SIG_3A_3:
        lda #$3B
        sta MMU0
        lda $0000
        cmpa #$3B
        beq SIG_3B_0
        jmp EXT_FAIL
SIG_3B_0:
        lda $2000
        cmpa #$6E
        beq SIG_3B_1
        jmp EXT_FAIL
SIG_3B_1:
        lda $3DFF
        cmpa #$91
        beq SIG_3B_2
        jmp EXT_FAIL
SIG_3B_2:
        lda $3FFF
        cmpa #$C4
        beq SIG_3B_3
        jmp EXT_FAIL
SIG_3B_3:
        lda #$3C
        sta MMU0
        lda $0000
        cmpa #$3C
        beq SIG_3C_0
        jmp EXT_FAIL
SIG_3C_0:
        lda $2000
        cmpa #$69
        beq SIG_3C_1
        jmp EXT_FAIL
SIG_3C_1:
        lda $3DFF
        cmpa #$96
        beq SIG_3C_2
        jmp EXT_FAIL
SIG_3C_2:
        lda $3FFF
        cmpa #$C3
        beq SIG_3C_3
        jmp EXT_FAIL
SIG_3C_3:
        lda #$3D
        sta MMU0
        lda $0000
        cmpa #$3D
        beq SIG_3D_0
        jmp EXT_FAIL
SIG_3D_0:
        lda $2000
        cmpa #$68
        beq SIG_3D_1
        jmp EXT_FAIL
SIG_3D_1:
        lda $3DFF
        cmpa #$97
        beq SIG_3D_2
        jmp EXT_FAIL
SIG_3D_2:
        lda $3FFF
        cmpa #$C2
        beq SIG_3D_3
        jmp EXT_FAIL
SIG_3D_3:
        lda #$3E
        sta MMU0
        lda $0000
        cmpa #$3E
        beq SIG_3E_0
        jmp EXT_FAIL
SIG_3E_0:
        lda $2000
        cmpa #$6B
        beq SIG_3E_1
        jmp EXT_FAIL
SIG_3E_1:
        lda $3DFF
        cmpa #$94
        beq SIG_3E_2
        jmp EXT_FAIL
SIG_3E_2:
        lda $3FFF
        cmpa #$C1
        beq SIG_3E_3
        jmp EXT_FAIL
SIG_3E_3:
        lda #$3F
        sta MMU0
        lda $0000
        cmpa #$3F
        beq SIG_3F_0
        jmp EXT_FAIL
SIG_3F_0:
        lda $2000
        cmpa #$6A
        beq SIG_3F_1
        jmp EXT_FAIL
SIG_3F_1:
        lda $3DFF
        cmpa #$95
        beq SIG_3F_2
        jmp EXT_FAIL
SIG_3F_2:
        lda $3FFF
        cmpa #$C0
        beq SIG_3F_3
        jmp EXT_FAIL
SIG_3F_3:
        lda #$20
        sta MMU0
        ldx #SIGN_OK
        ldy #SIGN_DONE
        jmp PRINT
SIGN_DONE:
        cmpu #9
        beq WIN_BEGIN
        cmpu #7
        beq FULL_OK
        jmp EXT_RESTORE
FULL_OK:
        ldx #FULL_OK_MSG
        ldy #FULL_END
        jmp PRINT
FULL_END:
        jmp EXT_RESTORE
WIN_BEGIN:
        ldx #WIN0_MSG
        ldy #WIN0_BEGIN
        jmp PRINT
WIN0_BEGIN:
        ldu #$20
WIN0_LOOP:
        tfr u,d
        stb MMU0
        tfr u,d
        eorb #$00
        cmpb $0000
        beq WIN0_SIG0
        jmp EXT_FAIL
WIN0_SIG0:
        tfr u,d
        eorb #$55
        cmpb $2000
        beq WIN0_SIG1
        jmp EXT_FAIL
WIN0_SIG1:
        tfr u,d
        eorb #$AA
        cmpb $3DFF
        beq WIN0_SIG2
        jmp EXT_FAIL
WIN0_SIG2:
        tfr u,d
        eorb #$FF
        cmpb $3FFF
        beq WIN0_SIG3
        jmp EXT_FAIL
WIN0_SIG3:
        lda $4000
        cmpa #$21
        beq WIN0_GUARD1
        jmp EXT_FAIL
WIN0_GUARD1:
        lda $8000
        cmpa #$22
        beq WIN0_GUARD2
        jmp EXT_FAIL
WIN0_GUARD2:
        tfr u,d
        eorb #$90
        stb $0001
        cmpb $0001
        beq WIN0_WRITEOK
        jmp EXT_FAIL
WIN0_WRITEOK:
        leau 1,u
        cmpu #$40
        bne WIN0_LOOP
        lda #$20
        sta MMU0
        ldu #$20
WIN0_CROSS:
        tfr u,d
        stb MMU0
        eorb #$90
        cmpb $0001
        beq WIN0_CROSSOK
        jmp EXT_FAIL
WIN0_CROSSOK:
        leau 1,u
        cmpu #$40
        bne WIN0_CROSS
        lda #$20
        sta MMU0
        ldx #WIN0_OK
        ldy #WIN0_END
        jmp PRINT
WIN0_END:
        ldx #WIN1_MSG
        ldy #WIN1_BEGIN
        jmp PRINT
WIN1_BEGIN:
        ldu #$20
WIN1_LOOP:
        tfr u,d
        stb MMU1
        tfr u,d
        eorb #$00
        cmpb $4000
        beq WIN1_SIG0
        jmp EXT_FAIL
WIN1_SIG0:
        tfr u,d
        eorb #$55
        cmpb $6000
        beq WIN1_SIG1
        jmp EXT_FAIL
WIN1_SIG1:
        tfr u,d
        eorb #$AA
        cmpb $7DFF
        beq WIN1_SIG2
        jmp EXT_FAIL
WIN1_SIG2:
        tfr u,d
        eorb #$FF
        cmpb $7FFF
        beq WIN1_SIG3
        jmp EXT_FAIL
WIN1_SIG3:
        lda $0000
        cmpa #$20
        beq WIN1_GUARD0
        jmp EXT_FAIL
WIN1_GUARD0:
        lda $8000
        cmpa #$22
        beq WIN1_GUARD2
        jmp EXT_FAIL
WIN1_GUARD2:
        tfr u,d
        eorb #$91
        stb $4001
        cmpb $4001
        beq WIN1_WRITEOK
        jmp EXT_FAIL
WIN1_WRITEOK:
        leau 1,u
        cmpu #$40
        bne WIN1_LOOP
        lda #$21
        sta MMU1
        ldu #$20
WIN1_CROSS:
        tfr u,d
        stb MMU0
        eorb #$91
        cmpb $0001
        beq WIN1_CROSSOK
        jmp EXT_FAIL
WIN1_CROSSOK:
        leau 1,u
        cmpu #$40
        bne WIN1_CROSS
        lda #$20
        sta MMU0
        ldx #WIN1_OK
        ldy #WIN1_END
        jmp PRINT
WIN1_END:
        ldx #WIN2_MSG
        ldy #WIN2_BEGIN
        jmp PRINT
WIN2_BEGIN:
        ldu #$20
WIN2_LOOP:
        tfr u,d
        stb MMU2
        tfr u,d
        eorb #$00
        cmpb $8000
        beq WIN2_SIG0
        jmp EXT_FAIL
WIN2_SIG0:
        tfr u,d
        eorb #$55
        cmpb $A000
        beq WIN2_SIG1
        jmp EXT_FAIL
WIN2_SIG1:
        tfr u,d
        eorb #$AA
        cmpb $BDFF
        beq WIN2_SIG2
        jmp EXT_FAIL
WIN2_SIG2:
        tfr u,d
        eorb #$FF
        cmpb $BFFF
        beq WIN2_SIG3
        jmp EXT_FAIL
WIN2_SIG3:
        lda $0000
        cmpa #$20
        beq WIN2_GUARD0
        jmp EXT_FAIL
WIN2_GUARD0:
        lda $4000
        cmpa #$21
        beq WIN2_GUARD1
        jmp EXT_FAIL
WIN2_GUARD1:
        tfr u,d
        eorb #$92
        stb $8001
        cmpb $8001
        beq WIN2_WRITEOK
        jmp EXT_FAIL
WIN2_WRITEOK:
        leau 1,u
        cmpu #$40
        bne WIN2_LOOP
        lda #$22
        sta MMU2
        ldu #$20
WIN2_CROSS:
        tfr u,d
        stb MMU0
        eorb #$92
        cmpb $0001
        beq WIN2_CROSSOK
        jmp EXT_FAIL
WIN2_CROSSOK:
        leau 1,u
        cmpu #$40
        bne WIN2_CROSS
        lda #$20
        sta MMU0
        ldx #WIN2_OK
        ldy #WIN2_END
        jmp PRINT
WIN2_END:
        ldx #WIN3_MSG
        ldy #WIN3_BEGIN
        jmp PRINT
WIN3_BEGIN:
        lda #0
        sta MMU1
        jmp $7000
WIN3_RETURN:
        lda #$21
        sta MMU1
        ldu #$20
WIN3_CROSS:
        tfr u,d
        stb MMU0
        eorb #$93
        cmpb $0001
        beq WIN3_CROSSOK
        jmp EXT_FAIL
WIN3_CROSSOK:
        leau 1,u
        cmpu #$40
        bne WIN3_CROSS
        lda #$20
        sta MMU0
        ldx #WIN3_OK
        ldy #WIN3_END
        jmp PRINT
WIN3_END:
        ldx #WIN_ALL_OK
        ldy #WIN_ALL_END
        jmp PRINT
WIN_ALL_END:
        jmp EXT_RESTORE
WIN3_FAILED:
        lda #$21
        sta MMU1
        jmp EXT_FAIL
EXT_RESTORE:
        lda #$20
        sta MMU0
        lda #$21
        sta MMU1
        lda #$22
        sta MMU2
        lds #$C000
        ldx #RESTORE_MSG
        ldy #RESTORED
        jmp PRINT
RESTORED:
        jmp STACK_TEST
EXT_FAIL:
        lda #$20
        sta MMU0
        lda #$21
        sta MMU1
        lda #$22
        sta MMU2
        jmp FAIL
FULL_HEAD:
        fcc "Full 512KB RAM test (destructive)"
        fcb 13,10,0
FULL_PAGE_MSG:
        fcc "Page $"
        fcb 0
FULL_PAGE_OK:
        fcc " ... PASS"
        fcb 13,10,0
SIGN_HEAD:
        fcc "Writing unique signatures to 32 pages..."
        fcb 13,10,0
SIGN_VERIFY_MSG:
        fcc "Verifying all 32 page signatures..."
        fcb 13,10,0
SIGN_OK:
        fcc "BANK INDEPENDENCE TEST PASSED"
        fcb 13,10,0
FULL_OK_MSG:
        fcc "FULL RAM TEST PASSED (32/32 pages, 512KB)"
        fcb 13,10,0
WIN0_MSG:
        fcc "Window 0: all 32 pages read/write and guard checks..."
        fcb 13,10,0
WIN0_OK:
        fcc "Window 0 ... PASS"
        fcb 13,10,0
WIN1_MSG:
        fcc "Window 1: all 32 pages read/write and guard checks..."
        fcb 13,10,0
WIN1_OK:
        fcc "Window 1 ... PASS"
        fcb 13,10,0
WIN2_MSG:
        fcc "Window 2: all 32 pages read/write and guard checks..."
        fcb 13,10,0
WIN2_OK:
        fcc "Window 2 ... PASS"
        fcb 13,10,0
WIN3_MSG:
        fcc "Window 3: execute from Flash alias in Window 1..."
        fcb 13,10,0
WIN3_OK:
        fcc "Window 3 ... PASS"
        fcb 13,10,0
WIN_ALL_OK:
        fcc "ALL FOUR MMU WINDOWS PASSED"
        fcb 13,10,0
RESTORE_MSG:
        fcc "MMU mapping restored, stack reinitialized."
        fcb 13,10,0
BOOT:
        fcc "RCBus-6809E Diagnostic ROM v1.0"
        fcb 13,10
        fcc "Flash Boot / UART TX OK"
        fcb 13,10
        fcc "MMU setup: writing 20 21 22 00"
        fcb 13,10
        fcb 0
BEFORE:
        fcc "MMU enable: writing 01 to FE7C"
        fcb 13,10
        fcb 0
AFTER:
        fcc "MMU enable: ROM execution continues"
        fcb 13,10
        fcb 0
BANK0:
        fcc "RAM Bank 0 test ($0000-$3FFF) ... "
        fcb 0
PASS0:
        fcc "PASS"
        fcb 13,10
        fcb 0
BANK1:
        fcc "RAM Bank 1 test ($4000-$7FFF) ... "
        fcb 0
PASS1:
        fcc "PASS"
        fcb 13,10
        fcb 0
BANK2:
        fcc "RAM Bank 2 test ($8000-$BFFF) ... "
        fcb 0
PASS2:
        fcc "PASS"
        fcb 13,10
        fcb 0
INDEP:
        fcc "Bank independence ... "
        fcb 0
SUCCESS:
        fcc "PASS"
        fcb 13,10
        fcc "RAM TESTS PASSED"
        fcb 13,10
        fcb 0
ERROR:
        fcc "FAIL"
        fcb 13,10
        fcc "TEST STOPPED - reset to retry"
        fcb 13,10
        fcb 0
STACK_MSG:
        fcc "Stack PSHS/PULS test ... "
        fcb 0
SUB_MSG:
        fcc "Nested JSR/RTS test ... "
        fcb 0
OK_MSG:
        fcc "PASS"
        fcb 13,10
        fcb 0
AUTO_OK:
        fcc "PASS"
        fcb 13,10
        fcc "AUTOMATIC TESTS PASSED"
        fcb 13,10
        fcb 0
MENU_MSG:
        fcb 13,10
        fcc "Diagnostic Monitor"
        fcb 13,10
        fcc "1. Basic RAM + stack + subroutine tests"
        fcb 13,10
        fcc "2. Stack + subroutine tests"
        fcb 13,10
        fcc "3. Nested subroutine test"
        fcb 13,10
        fcc "4. UART A echo (ESC exits)"
        fcb 13,10
        fcc "5. UART B echo (ESC on A or B exits)"
        fcb 13,10
        fcc "6. Basic automatic tests"
        fcb 13,10
        fcc "7. Full 512KB RAM test"
        fcb 13,10
        fcc "8. All 32 banks independence test"
        fcb 13,10
        fcc "9. All four MMU windows test"
        fcb 13,10
        fcc "A. ROM to RAM execution test"
        fcb 13,10
        fcc "B. RAM vector / SWI / RTI test"
        fcb 13,10
        fcc "C. IDE status / register test"
        fcb 13,10
        fcc "D. CF IDENTIFY DEVICE"
        fcb 13,10
        fcc "E. Read sector / HEX dump"
        fcb 13,10
        fcc "F. Read 4 consecutive sectors"
        fcb 13,10
        fcc "G. Write / verify / restore sector (WARNING)"
        fcb 13,10
        fcc "I. VDP 16KB VRAM test (destructive)"
        fcb 13,10
        fcc "J. VDP text display test"
        fcb 13,10
        fcc "K. VBlank polling test (60 events)"
        fcb 13,10
        fcc "L. VDP IRQ / divide by 6 test"
        fcb 13,10
        fcc "M. VDP backdrop colors (key advances, ESC exits)"
        fcb 13,10
        fcc "N. VDP Graphics I color bars"
        fcb 13,10
        fcc "O. VDP manual register write"
        fcb 13,10
        fcc "P. VDP VRAM dump (64 bytes)"
        fcb 13,10
        fcc "Q/R. UART A/B RX IRQ (ABC)"
        fcb 13,10
        fcc "S. UART A TX IRQ"
        fcb 13,10
        fcc "T. VDP + UART A shared IRQ (ABC)"
        fcb 13,10
        fcc "U. All RAM VDP + UART TX IRQ"
        fcb 13,10
        fcc "V. CF read + timer IRQ"
        fcb 13,10
        fcc "W. MMU switching + timer IRQ"
        fcb 13,10
        fcc "X. 3600 VBlank events"
        fcb 13,10
        fcc "Y. IRQ register restoration"
        fcb 13,10
        fcc "H. Help / Z. Auto IRQ suite"
        fcb 13,10
        fcb 0
PROMPT_MSG:
        fcc "DIAG> "
        fcb 0
ECHO_A_MSG:
        fcb 13,10
        fcc "UART A echo: type characters. ESC exits."
        fcb 13,10
        fcb 0
ECHO_B_MSG:
        fcb 13,10
        fcc "UART B echo: connect B at 115200 8N1. ESC on A or B exits."
        fcb 13,10
        fcb 0
; Integration diagnostics. State in fixed RAM W0, stack W2.
I9_ACTIVE equ $1800
I9_MODE equ $1801
I9_VHI equ $1802
I9_VLO equ $1803
I9_THI equ $1804
I9_TLO equ $1805
I9_DIV equ $1806
I9_RX equ $1807
I9_EXPECT equ $1808
I9_ERR equ $1809
I9_STRAY equ $180A
I9_TX equ $180B
I9_SEEN equ $180C
I9_WORK equ $180D
I9_RAM equ $180E
I9_GOALH equ $180F
I9_GOALL equ $1810
I9_OVER equ $1811
I9_PHASE equ $1812
I9_WATCHH equ $1813
I9_WATCHL equ $1814
I9_STUB equ $0240
I9_DISPATCH:
        cmpa #$51
        blo I9_UNKNOWN
        cmpa #$59
        bhi I9_UNKNOWN
        sta I9_MODE
        ldx #I9_WARN
        jsr R_PRINT
        jsr CF_GET
        cmpa #$59
        beq I9_BEGIN
        jmp MENU
I9_UNKNOWN:
        jmp COMMAND
I9_BEGIN:
        orcc #$50
        lda #0
        ldx #I9_ACTIVE
I9_CLEAR:
        sta ,x+
        cmpx #$1815
        beq I9_CLEAR_DONE
        cmpx #I9_MODE
        bne I9_CLEAR
        leax 2,x
        ; X now VLO; VHI explicitly clear below
        bra I9_CLEAR
I9_CLEAR_DONE:
        sta I9_VHI
        sta UART_IER
        sta $FEC9
        lda #$41
        sta I9_EXPECT
        jsr V_QUIET
        ; initialise B, no interrupt until enabled
        lda #3
        sta $FECB
        lda #$83
        sta $FECB
        lda #1
        sta $FEC8
        lda #0
        sta $FEC9
        lda #3
        sta $FECB
        lda #$0B
        sta $FECC
        sta UART_MCR
        lda #7
        sta $FECA
        lda #7
        sta UART_FCR
        lda I9_MODE
        cmpa #$56
        bne I9_NOT_CF
        jsr CF_INIT
        cmpa #0
        beq I9_CF_INIT_OK
        lda #3
        sta UART_MCR
        sta $FECC
        jmp CF_ERROR
I9_CF_INIT_OK:
        lda #0
        sta CF_L0
        sta CF_L1
        sta CF_L2
        sta CF_L3
I9_NOT_CF:
        lda I9_MODE
        cmpa #$55
        beq I9_COPY_START
        jmp I9_RUN
I9_COPY_START:
        ; Copy complete mapped ROM except I/O hole to RAM bank 3 via W1.
        lda #$23
        sta MMU1
        ldx #$C000
        ldy #$4000
I9_COPY1:
        lda ,x+
        sta ,y+
        cmpx #$FE00
        bne I9_COPY1
        ldx #$FF00
        ldy #$7F00
I9_COPY2:
        lda ,x+
        sta ,y+
        cmpx #0
        bne I9_COPY2
        ldx #$C000
        ldy #$4000
I9_VERIFY1:
        lda ,x+
        cmpa ,y+
        bne I9_COPY_BAD
        cmpx #$FE00
        bne I9_VERIFY1
        ldx #$FF00
        ldy #$7F00
I9_VERIFY2:
        lda ,x+
        cmpa ,y+
        bne I9_COPY_BAD
        cmpx #0
        bne I9_VERIFY2
        lda #$21
        sta MMU1
        ldx #I9_SWITCH_CODE
        ldy #I9_STUB
I9_COPY_STUB:
        lda ,x+
        sta ,y+
        cmpx #I9_SWITCH_END
        bne I9_COPY_STUB
        ldx #I9_SWITCH_CODE
        ldy #I9_STUB
I9_STUB_VERIFY:
        lda ,x+
        cmpa ,y+
        bne I9_COPY_BAD
        cmpx #I9_SWITCH_END
        bne I9_STUB_VERIFY
        lda #1
        sta I9_RAM
        jmp I9_STUB
I9_COPY_BAD:
        lda #$21
        sta MMU1
        jmp FAIL
I9_SWITCH_CODE:
        lda #$23
        sta MMU3
        jmp I9_RUN
I9_SWITCH_END:
I9_RUN:
        lda #1
        sta I9_ACTIVE
        lda #0
        sta I9_GOALH
        lda #60
        sta I9_GOALL
        lda I9_MODE
        cmpa #$56
        beq I9_GOAL_600
        cmpa #$54
        bne I9_NOT_T
I9_GOAL_600:
        lda #2
        sta I9_GOALH
        lda #$58
        sta I9_GOALL
I9_NOT_T:
        lda I9_MODE
        cmpa #$58
        bne I9_NOT_X
        lda #14
        sta I9_GOALH
        lda #$10
        sta I9_GOALL
I9_NOT_X:
        ldx #I9_START_MSG
        jsr R_PRINT
        lda I9_MODE
        cmpa #$51
        beq I9_ENABLE_A
        cmpa #$52
        beq I9_ENABLE_B
        cmpa #$53
        beq I9_ENABLE_TX
        cmpa #$55
        bne I9_ENABLE_SHARED
        lda #2
        sta UART_IER
        bra I9_ENABLE_VDP
I9_ENABLE_SHARED:
        cmpa #$54
        bne I9_ENABLE_VDP
        lda #1
        sta UART_IER
        bra I9_ENABLE_VDP
I9_ENABLE_A:
        lda #1
        sta UART_IER
        bra I9_ENABLE_CPU
I9_ENABLE_B:
        lda #1
        sta $FEC9
        bra I9_ENABLE_CPU
I9_ENABLE_TX:
        lda #2
        sta UART_IER
        bra I9_ENABLE_CPU
I9_ENABLE_VDP:
        jsr V_STATUS
        lda V_R1
        ora #$20
        ldb #$81
        jsr V_REG
I9_ENABLE_CPU:
        andcc #$EF
        lda I9_MODE
        cmpa #$56
        bne I9_NOT_V
        jmp I9_CF_RUN
I9_NOT_V:
        cmpa #$59
        bne I9_NOT_Y
        jmp I9_REG_RUN
I9_NOT_Y:
        ldu #32
        lda I9_MODE
        cmpa #$58
        bne I9_TIMEOUT_SHORT
        ldu #$100
        bra I9_OUTER
I9_TIMEOUT_SHORT:
        cmpa #$53
        bhi I9_OUTER
        ldu #16
        cmpa #$53
        bne I9_OUTER
        ldu #4
I9_OUTER:
        ldy #$FFFF
I9_WAIT:
        lda I9_STRAY
        beq I9_LONG_0_0
        jmp I9_DONE_JUMP
I9_LONG_0_0:
        lda I9_ERR
        beq I9_LONG_0_1
        jmp I9_DONE_JUMP
I9_LONG_0_1:
        lda I9_MODE
        cmpa #$53
        beq I9_WAIT_TX
        blo I9_WAIT_RX
        cmpa #$57
        bne I9_WAIT_TIMER
        lda #$A5
        sta $4000
        lda #$24
        sta MMU1
        lda #1
        sta I9_PHASE
        lda #$5A
        sta $4000
        cmpa $4000
        beq I9_W_OK
        inc I9_ERR
I9_W_OK:
        lda #0
        sta I9_PHASE
        orcc #$10
        lda #$21
        sta MMU1
        lda $4000
        cmpa #$A5
        beq I9_W_GUARD_OK
        inc I9_ERR
I9_W_GUARD_OK:
        lda I9_VHI
        cmpa I9_GOALH
        bne I9_W_UNMASK
        lda I9_VLO
        cmpa I9_GOALL
        beq I9_WAIT_TIMER
I9_W_UNMASK:
        lda I9_STRAY
        bne I9_WAIT_TIMER
        andcc #$EF
        lda I9_WORK
        cmpa #$FF
        beq I9_WAIT_TIMER
        inc I9_WORK
I9_WAIT_TIMER:
        lda I9_VHI
        cmpa I9_GOALH
        bne I9_NEXT
        lda I9_VLO
        cmpa I9_GOALL
        beq I9_DONE_JUMP
        bra I9_NEXT
I9_WAIT_RX:
        lda I9_RX
        cmpa #3
        beq I9_DONE_JUMP
        bra I9_NEXT
I9_WAIT_TX:
        lda I9_TX
        beq I9_LONG_0_2
        jmp I9_DONE_JUMP
I9_LONG_0_2:
I9_NEXT:
        leay -1,y
        beq I9_LONG_1_0
        jmp I9_WAIT
I9_LONG_1_0:
        leau -1,u
        cmpu #0
        beq I9_TIMEOUT
        jmp I9_OUTER
I9_TIMEOUT:
        inc I9_ERR
I9_DONE_JUMP:
        jmp I9_FINISH
I9_CF_RUN:
        ; 64 read/compare pairs, then wait for the timer goal.
        lda #64
        sta CF_NUM
I9_CF_LOOP:
        ldx #CF_BUF
        jsr CF_READ_ONE
        cmpa #0
        bne I9_CF_BAD
        ldx #CF_TEST
        jsr CF_READ_ONE
        cmpa #0
        bne I9_CF_BAD
        ldx #CF_BUF
        ldy #CF_TEST
        jsr CF_COMPARE
        cmpa #0
        bne I9_CF_BAD
        inc I9_WORK
        inc CF_L0
        dec CF_NUM
        bne I9_CF_LOOP
        lda #0
        sta I9_PHASE
        ldu #32
        jmp I9_OUTER
I9_CF_BAD:
        inc I9_ERR
        jmp I9_FINISH
I9_REG_RUN:
        ; Verify A,B,X,Y,U,DP,C across IRQ while polling with TST/DEC.
        orcc #$10
        lda #0
        sta I9_SEEN
        lda #$36
        tfr a,dp
        lda #$5A
        ldb #$A5
        ldx #$1234
        ldy #$5678
        ldu #$9ABC
        orcc #1
        andcc #$EF
I9_REG_WAIT:
        tst I9_SEEN
        bne I9_REG_CHECK
        tst I9_STRAY
        bne I9_REG_BAD
        ; 16-bit bounded countdown in RAM; do not modify test registers.
        dec I9_WATCHL
        bne I9_REG_WAIT
        dec I9_WATCHH
        bne I9_REG_WAIT
        bra I9_REG_BAD
I9_REG_CHECK:
        bhs I9_REG_BAD
        cmpa #$5A
        bne I9_REG_BAD
        cmpb #$A5
        bne I9_REG_BAD
        cmpx #$1234
        bne I9_REG_BAD
        cmpy #$5678
        bne I9_REG_BAD
        cmpu #$9ABC
        bne I9_REG_BAD
        tfr dp,a
        cmpa #$36
        bne I9_REG_BAD
        lda #0
        tfr a,dp
        sta I9_RAM
        ldu #32
        jmp I9_OUTER
I9_REG_BAD:
        lda #0
        tfr a,dp
        sta I9_RAM
        inc I9_ERR
        jmp I9_FINISH
I9_FINISH:
        orcc #$50
        lda #0
        sta UART_IER
        sta $FEC9
        sta I9_ACTIVE
        lda #3
        sta UART_MCR
        sta $FECC
        jsr V_QUIET
        jsr V_STATUS
        lda I9_RAM
        beq I9_REPORT
        ; restore Flash using copied RAM stub, with no outstanding JSR frame
        ldx #I9_RETURN_CODE
        ldy #I9_STUB
I9_RET_COPY:
        lda ,x+
        sta ,y+
        cmpx #I9_RETURN_END
        bne I9_RET_COPY
        jmp I9_STUB
I9_RETURN_CODE:
        lda #0
        sta MMU3
        jmp I9_REPORT
I9_RETURN_END:
I9_REPORT:
        ldx #I9_RESULT
        jsr R_PRINT
        ldx #I9_VHI
        ldy #11
I9_REPORT_LOOP:
        lda ,x+
        ; CF_HEX does not modify X/Y
        jsr CF_HEX
        lda #$20
        jsr CF_PUTC
        leay -1,y
        bne I9_REPORT_LOOP
        ldx #I9_EXTRA
        jsr R_PRINT
        lda I9_WORK
        jsr CF_HEX
        lda #$20
        jsr CF_PUTC
        lda I9_OVER
        jsr CF_HEX
        jsr CF_NL
        lda I9_ERR
        beq I9_LONG_2_0
        jmp I9_FAIL
I9_LONG_2_0:
        lda I9_STRAY
        beq I9_LONG_2_1
        jmp I9_FAIL
I9_LONG_2_1:
        cmps #$C000
        beq I9_LONG_2_2
        jmp I9_FAIL
I9_LONG_2_2:
        lda I9_MODE
        cmpa #$53
        bhs I9_LONG_3_0
        jmp I9_RX_CHECK
I9_LONG_3_0:
        bne I9_CHECK_TIMER
        lda I9_TX
        cmpa #1
        beq I9_LONG_2_3
        jmp I9_FAIL
I9_LONG_2_3:
        jmp I9_PASS
I9_CHECK_TIMER:
        lda I9_VHI
        cmpa I9_GOALH
        beq I9_LONG_2_4
        jmp I9_FAIL
I9_LONG_2_4:
        lda I9_VLO
        cmpa I9_GOALL
        beq I9_LONG_2_5
        jmp I9_FAIL
I9_LONG_2_5:
        lda I9_DIV
        beq I9_LONG_2_6
        jmp I9_FAIL
I9_LONG_2_6:
        lda I9_MODE
        cmpa #$58
        bne I9_NOT_X_CHECK
        lda I9_THI
        cmpa #2
        beq I9_LONG_2_7
        jmp I9_FAIL
I9_LONG_2_7:
        lda I9_TLO
        cmpa #$58
        beq I9_LONG_2_8
        jmp I9_FAIL
I9_LONG_2_8:
        jmp I9_PASS
I9_NOT_X_CHECK:
        lda I9_THI
        beq I9_LONG_2_9
        jmp I9_FAIL
I9_LONG_2_9:
        lda I9_MODE
        cmpa #$56
        beq I9_CHECK_100
        cmpa #$54
        bne I9_SHORT_CHECK
I9_CHECK_100:
        lda I9_TLO
        cmpa #100
        beq I9_LONG_2_10
        jmp I9_FAIL
I9_LONG_2_10:
        lda I9_MODE
        cmpa #$56
        bne I9_RX_CHECK
        lda I9_WORK
        cmpa #64
        bne I9_FAIL
        bra I9_OVER_CHECK
I9_SHORT_CHECK:
        lda I9_TLO
        cmpa #10
        beq I9_LONG_2_11
        jmp I9_FAIL
I9_LONG_2_11:
        lda I9_MODE
        cmpa #$55
        bne I9_NOT_U_CHECK
        lda I9_TX
        cmpa #1
        bne I9_FAIL
        jmp I9_PASS
I9_NOT_U_CHECK:
        cmpa #$56
        bne I9_NOT_V_CHECK
        lda I9_WORK
        cmpa #64
        beq I9_LONG_2_12
        jmp I9_FAIL
I9_LONG_2_12:
        bra I9_OVER_CHECK
I9_NOT_V_CHECK:
        cmpa #$57
        bne I9_PASS
I9_OVER_CHECK:
        lda I9_OVER
        beq I9_FAIL
        jmp I9_PASS
I9_RX_CHECK:
        lda I9_RX
        cmpa #3
        beq I9_LONG_2_13
        jmp I9_FAIL
I9_LONG_2_13:
I9_PASS:
        ldx #I9_OK
        jsr R_PRINT
        jmp Z_PASS
I9_FAIL:
        lds #$C000
        ldx #I9_BAD
        jsr R_PRINT
        jmp Z_FAIL
I9_VECTOR:
        lda I9_ACTIVE
        cmpa #1
        beq I9_HANDLER
        jmp V_IRQ_HANDLER
I9_HANDLER:
        lda #0
        sta I9_SEEN
        lda I9_MODE
        cmpa #$54
        blo I9_UART
        lda VDP_CTRL
        anda #$80
        beq I9_UART
        inc I9_SEEN
        lda I9_PHASE
        beq I9_NO_OVER
        lda I9_OVER
        cmpa #$FF
        beq I9_NO_OVER
        inc I9_OVER
I9_NO_OVER:
        inc I9_VLO
        bne I9_VCOUNT
        inc I9_VHI
I9_VCOUNT:
        inc I9_DIV
        lda I9_DIV
        cmpa #6
        bne I9_GOAL
        lda #0
        sta I9_DIV
        inc I9_TLO
        bne I9_GOAL
        inc I9_THI
I9_GOAL:
        lda I9_VHI
        cmpa I9_GOALH
        bne I9_UART
        lda I9_VLO
        cmpa I9_GOALL
        bne I9_UART
        ; mask on return at exact goal; main may still finish its CF operation
        lda ,s
        ora #$10
        sta ,s
I9_UART:
        lda I9_MODE
        cmpa #$52
        beq I9_UART_B
        cmpa #$53
        beq I9_UART_TX
        cmpa #$55
        beq I9_UART_TX
        cmpa #$51
        beq I9_UART_A
        cmpa #$54
        bne I9_CHECK_IRQ
I9_UART_A:
        lda $FEC2
        anda #1
        bne I9_CHECK_IRQ
        inc I9_SEEN
        ldb UART_LSR
        bitb #$1E
        beq I9_RX_A_OK
        inc I9_ERR
I9_RX_A_OK:
        bitb #1
        beq I9_CHECK_IRQ
        lda UART_THR
        bra I9_RX_BYTE
I9_UART_B:
        lda $FECA
        anda #1
        bne I9_CHECK_IRQ
        inc I9_SEEN
        ldb $FECD
        bitb #$1E
        beq I9_RX_B_OK
        inc I9_ERR
I9_RX_B_OK:
        bitb #1
        beq I9_CHECK_IRQ
        lda $FEC8
I9_RX_BYTE:
        cmpa I9_EXPECT
        beq I9_RX_MATCH
        inc I9_ERR
I9_RX_MATCH:
        inc I9_EXPECT
        inc I9_RX
        bra I9_CHECK_IRQ
I9_UART_TX:
        lda $FEC2
        anda #$0F
        cmpa #2
        bne I9_CHECK_IRQ
        inc I9_SEEN
        lda #0
        sta UART_IER
        lda #$21
        sta UART_THR
        inc I9_TX
I9_CHECK_IRQ:
        lda I9_SEEN
        bne I9_RTI
        inc I9_STRAY
        lda ,s
        ora #$10
        sta ,s
I9_RTI:
        rti
I9_WARN:
        fcc "Shared INT wiring verified? Type Y: "
        fcb 0
I9_START_MSG:
        fcc "IRQ test running. Q/R/T: type ABC (no Enter). R uses UART B."
        fcb 13,10,0
I9_RESULT:
        fcc "Hex: VBlank(2) ticks(2) div RX next ERR stray TX seen: "
        fcb 0
I9_EXTRA:
        fcc " work overlap: "
        fcb 0
I9_OK:
        fcc "INTEGRATED IRQ TEST PASSED"
        fcb 13,10,0
I9_BAD:
        fcc "INTEGRATED IRQ TEST FAILED (timeout/error/count/stack)"
        fcb 13,10,0

; No live stack frames across mapping changes. Mode at RAM $0100.
RAM_EXEC_TEST:
        orcc #$50
        ldx #R_COPY_MSG
        ldy #R_COPY_START
        jmp PRINT
R_COPY_START:
        lda #$23
        sta MMU1
        ldx #$F200
        ldy #$7200
R_COPY:
        lda ,x+
        sta ,y+
        cmpx #$F600
        bne R_COPY
        ldx #$F200
        ldy #$7200
R_VERIFY:
        lda ,x+
        cmpa ,y+
        bne R_COPY_BAD
        cmpx #$F600
        bne R_VERIFY
        ; SWI vector $FFFA is physical offset $3FFA in bank 3.
        lda #$F5
        sta $7FFA
        lda #$00
        sta $7FFB
        lda $7FFA
        cmpa #$F5
        bne R_COPY_BAD
        lda $7FFB
        cmpa #0
        bne R_COPY_BAD
        lda #$21
        sta MMU1
        ; Copy low-RAM mapping switch and return stub.
        ldx #$F100
        ldy #$0200
R_STUB_COPY:
        lda ,x+
        sta ,y+
        cmpx #$F120
        bne R_STUB_COPY
        ldx #$F100
        ldy #$0200
R_STUB_VERIFY:
        lda ,x+
        cmpa ,y+
        bne R_STUB_BAD
        cmpx #$F120
        bne R_STUB_VERIFY
        ldx #R_SWITCH_MSG
        ldy #R_SWITCH
        jmp PRINT
R_SWITCH:
        jmp $0200
R_COPY_BAD:
        lda #$21
        sta MMU1
R_STUB_BAD:
        jmp FAIL
R_RETURN:
        lds #$C000
        lda $0101
        cmpa #$A5
        bne R_RETURN_BAD
        ldx #R_RETURN_MSG
        ldy #R_RETURN_OK
        jmp PRINT
R_RETURN_OK:
        jmp STACK_TEST
R_RETURN_BAD:
        jmp FAIL
R_COPY_MSG:
        fcc "Copying RAM payload and installing SWI vector..."
        fcb 13,10,0
R_SWITCH_MSG:
        fcc "Copy / vector / switch stub verification ... PASS"
        fcb 13,10
        fcc "Switching to all-RAM map 20 21 22 23..."
        fcb 13,10,0
R_RETURN_MSG:
        fcc "Flash mapping restored. ROM TO RAM EXECUTION TEST PASSED"
        fcb 13,10,0
        org $F000
TRAMPOLINE:
        ldu #$20
TR_LOOP:
        tfr u,d
        stb MMU3
        tfr u,d
        eorb #$00
        cmpb $C000
        bne TR_FAIL
        tfr u,d
        eorb #$55
        cmpb $E000
        bne TR_FAIL
        tfr u,d
        eorb #$AA
        cmpb $FDFF
        bne TR_FAIL
        tfr u,d
        eorb #$FF
        cmpb $FFFF
        bne TR_FAIL
        lda $0000
        cmpa #$20
        bne TR_FAIL
        lda $8000
        cmpa #$22
        bne TR_FAIL
        tfr u,d
        eorb #$93
        stb $C001
        cmpb $C001
        bne TR_FAIL
        leau 1,u
        cmpu #$40
        bne TR_LOOP
        lda #0
        sta MMU3
        jmp WIN3_RETURN
TR_FAIL:
        lda #0
        sta MMU3
        jmp WIN3_FAILED
; Position-independent switch stubs copied to $0200 and $0210.
        org $F100
        lda #$23
        sta MMU3
        jmp $F200
        org $F110
        lda #0
        sta MMU3
        jmp R_RETURN
; Payload is copied to the same logical addresses in RAM Bank 3.
        org $F200
R_PAYLOAD:
        lds #$C000
        lda #0
        sta $0101
        ; Verify high window really accepts writes (not Flash).
        lda #$5A
        sta $F5F0
        lda $F5F0
        cmpa #$5A
        bne R_BAD1
        lda #$A5
        sta $F5F0
        lda $F5F0
        cmpa #$A5
        bne R_BAD1
        ldx #R_RAM_MSG
        jsr R_PRINT
        lda #$5A
        ldb #$A5
        ldx #$1234
        pshs d,x
        cmps #$BFFC
        bne R_BAD1
        lda #0
        ldb #0
        ldx #0
        puls d,x
        cmpa #$5A
        bne R_BAD1
        cmpb #$A5
        bne R_BAD1
        cmpx #$1234
        bne R_BAD1
        cmps #$C000
        bne R_BAD1
        lda #$11
        jsr R_SUB1
        cmpa #$44
        bne R_BAD1
        cmps #$C000
        bne R_BAD1
        ldx #R_STACK_MSG
        jsr R_PRINT
        lda $0100
        cmpa #1
        beq R_SWI_TEST
        jmp R_PASS
R_BAD1:
        jmp R_BAD
R_SWI_TEST:
        ldx #R_SWI_MSG
        jsr R_PRINT
        lda #0
        sta $0102
        lda #$5A
        ldb #$A5
        ldx #$1234
        ldy #$5678
        ldu #$9ABC
        swi
        cmpa #$5A
        bne R_BAD2
        cmpb #$A5
        bne R_BAD2
        cmpx #$1234
        bne R_BAD2
        cmpy #$5678
        bne R_BAD2
        cmpu #$9ABC
        bne R_BAD2
        cmps #$C000
        bne R_BAD2
        lda $0102
        cmpa #$A5
        bne R_BAD2
        ldx #R_SWI_OK
        jsr R_PRINT
        jmp R_PASS
R_BAD2:
        jmp R_BAD
R_PASS:
        lda #$A5
        sta $0101
        jmp $0210
R_BAD:
        lda #0
        sta $0101
        jmp $0210
R_SUB1:
        adda #$11
        jsr R_SUB2
        adda #$11
        rts
R_SUB2:
        adda #$11
        rts
R_PRINT:
        lda ,x+
        beq R_PRINT_END
R_WAIT:
        ldb UART_LSR
        bitb #$20
        beq R_WAIT
        sta UART_THR
        bra R_PRINT
R_PRINT_END:
        rts
R_RAM_MSG:
        fcc "Flash unmapped. Running from RAM. RAM write / UART TX ... PASS"
        fcb 13,10,0
R_STACK_MSG:
        fcc "RAM execution: stack / nested JSR/RTS ... PASS"
        fcb 13,10,0
R_SWI_MSG:
        fcc "Executing SWI using RAM vector $FFFA..."
        fcb 13,10,0
R_SWI_OK:
        fcc "SWI handler / RTI / register and stack restoration ... PASS"
        fcb 13,10
        fcc "RAM VECTOR TEST PASSED"
        fcb 13,10,0
        org $F500
R_SWI_HANDLER:
        cmps #$BFF4
        bne R_HANDLER_BAD
        lda #$A5
        sta $0102
        ; Deliberately clobber registers to test full RTI restoration.
        lda #0
        ldb #0
        ldx #0
        ldy #0
        ldu #0
        rti
R_HANDLER_BAD:
        lda #0
        sta $0102
        rti

IDE_DATA equ $FE10
IDE_ERR equ $FE11
IDE_COUNT equ $FE12
IDE_L0 equ $FE13
IDE_L1 equ $FE14
IDE_L2 equ $FE15
IDE_HEAD equ $FE16
IDE_STAT equ $FE17
CF_BUF equ $1000
CF_BACK equ $1200
CF_TEST equ $1400
CF_L0 equ $1600
CF_L1 equ $1601
CF_L2 equ $1602
CF_L3 equ $1603
CF_NIB equ $1604
CF_NUM equ $1605
CF_FAILED equ $1606
CF_LAST equ $1607
CF_CMD equ $1608
CF_ROWS equ $1609
CF_COLS equ $160A
CF_TMP equ $160B
CF_FLUSH equ $160C
CF_STAGE equ $160D
CF_ERRSAVE equ $160E
CF_STSAVE equ $160F
CF_RETRY equ $1614
CF_EXPECT equ $1615
CF_ACTUAL equ $1616
CF_REMAIN equ $1617
        org $E400
; New routines use S in Bank 2; no MMU changes.
CF_STATUS:
        ldx #CF_ST_MSG
        jsr R_PRINT
        lda IDE_STAT
        jsr CF_HEX
        jsr CF_NL
        jsr CF_IDLE
        cmpa #0
        bne CF_ST_FAIL
        lda #$55
        sta IDE_COUNT
        lda #$AA
        sta IDE_L0
        lda IDE_COUNT
        cmpa #$55
        bne CF_ST_FAIL
        lda IDE_L0
        cmpa #$AA
        bne CF_ST_FAIL
        lda #$AA
        sta IDE_COUNT
        lda #$55
        sta IDE_L0
        lda IDE_COUNT
        cmpa #$AA
        bne CF_ST_FAIL
        lda IDE_L0
        cmpa #$55
        bne CF_ST_FAIL
        ldx #CF_REG_OK
        jsr R_PRINT
        jmp MENU
CF_ST_FAIL:
        jmp CF_ERROR
CF_IDENT:
        jsr CF_INIT
        cmpa #0
        bne CF_ID_FAIL
        ldx #CF_ID_OK
        jsr R_PRINT
        ldx #CF_MODEL
        jsr R_PRINT
        ldx #$1036
        ldy #$105E
        jsr CF_ATA_STRING
        ldx #CF_SERIAL
        jsr R_PRINT
        ldx #$1014
        ldy #$1028
        jsr CF_ATA_STRING
        ldx #CF_FW
        jsr R_PRINT
        ldx #$102E
        ldy #$1036
        jsr CF_ATA_STRING
        ldx #CF_CAP
        jsr R_PRINT
        lda $107B
        jsr CF_HEX
        lda $107A
        jsr CF_HEX
        lda $1079
        jsr CF_HEX
        lda $1078
        jsr CF_HEX
        jsr CF_NL
        ldx #CF_WORDS_MSG
        jsr R_PRINT
        ldx #$10A4
CF_WORD_LOOP:
        lda 1,x
        jsr CF_HEX
        lda ,x
        jsr CF_HEX
        lda #$20
        jsr CF_PUTC
        leax 2,x
        cmpx #$10B0
        bne CF_WORD_LOOP
        jsr CF_NL
        jsr CF_FLUSH_INFO
        jmp MENU
CF_ID_FAIL:
        jmp CF_ERROR
CF_READ:
        jsr CF_PREP
        cmpa #0
        bne CF_READ_FAIL
        ldx #CF_BUF
        jsr CF_READ_ONE
        cmpa #0
        bne CF_READ_FAIL
        ldx #CF_BUF
        jsr CF_DUMP
        ldx #CF_READ_OK
        jsr R_PRINT
        jmp MENU
CF_READ_FAIL:
        jmp CF_ERROR
CF_MULTI:
        jsr CF_PREP
        cmpa #0
        bne CF_MULTI_FAIL
        lda #4
        sta CF_NUM
CF_MULTI_LOOP:
        ldx #CF_BUF
        jsr CF_READ_ONE
        cmpa #0
        bne CF_MULTI_FAIL
        ldx #CF_TEST
        jsr CF_READ_ONE
        cmpa #0
        bne CF_MULTI_FAIL
        ldx #CF_BUF
        ldy #CF_TEST
        jsr CF_COMPARE
        cmpa #0
        bne CF_MULTI_FAIL
        jsr CF_SHOW_LBA
        ldx #CF_READ_OK
        jsr R_PRINT
        dec CF_NUM
        beq CF_MULTI_DONE
        inc CF_L0
        bne CF_MULTI_LOOP
        inc CF_L1
        bne CF_MULTI_LOOP
        inc CF_L2
        bne CF_MULTI_LOOP
        inc CF_L3
        lda CF_L3
        cmpa #$10
        beq CF_MULTI_FAIL
        bra CF_MULTI_LOOP
CF_MULTI_DONE:
        ldx #CF_MULTI_OK
        jsr R_PRINT
        jmp MENU
CF_MULTI_FAIL:
        jmp CF_ERROR
CF_WRITE:
        jsr CF_PREP
        cmpa #0
        beq CF_W_PREP_OK
        jmp CF_ERROR
CF_W_PREP_OK:
        lda CF_L0
        bne CF_W_NONZERO
        lda CF_L1
        bne CF_W_NONZERO
        lda CF_L2
        bne CF_W_NONZERO
        lda CF_L3
        bne CF_W_NONZERO
        ldx #CF_ZERO_MSG
        jsr R_PRINT
        jmp MENU
CF_W_NONZERO:
        jsr CF_SHOW_LBA
        ldx #CF_WARN
        jsr R_PRINT
        ldx #CF_CONFIRM
CF_CONFIRM_LOOP:
        jsr CF_GET
        cmpa ,x+
        bne CF_CANCEL
        cmpx #CF_CONFIRM_END
        bne CF_CONFIRM_LOOP
        ; backup twice and compare before any write
        ldx #CF_BACK
        jsr CF_READ_ONE
        cmpa #0
        bne CF_W_EARLY
        ldx #CF_BUF
        jsr CF_READ_ONE
        cmpa #0
        bne CF_W_EARLY
        ldx #CF_BACK
        ldy #CF_BUF
        jsr CF_COMPARE
        cmpa #0
        bne CF_W_EARLY
        ldx #CF_BACK_DUMP
        jsr R_PRINT
        ldx #CF_BACK
        jsr CF_DUMP
        ldx #CF_BACK_OK
        jsr R_PRINT
        lda #0
        sta CF_FAILED
        ldx #CF_TEST
        lda #$5A
CF_FILL:
        sta ,x+
        adda #1
        cmpx #$1600
        bne CF_FILL
        ldx #CF_TEST
        jsr CF_WRITE_ONE
        cmpa #0
        bne CF_W_BAD
        ldx #CF_BUF
        jsr CF_READ_ONE
        cmpa #0
        bne CF_W_BAD
        ldx #CF_TEST
        ldy #CF_BUF
        jsr CF_COMPARE
        cmpa #0
        bne CF_W_BAD
        ldx #CF_PATTERN_OK
        jsr R_PRINT
        bra CF_RESTORE
CF_CANCEL:
        ldx #CF_CANCEL_MSG
        jsr R_PRINT
        jmp MENU
CF_W_EARLY:
        jmp CF_ERROR
CF_W_BAD:
        jsr CF_REPORT
        lda #1
        sta CF_FAILED
        ldx #CF_PATTERN_BAD
        jsr R_PRINT
CF_RESTORE:
        ldx #CF_BACK
        jsr CF_WRITE_ONE
        cmpa #0
        bne CF_RESTORE_BAD
        ldx #CF_BUF
        jsr CF_READ_ONE
        cmpa #0
        bne CF_RESTORE_BAD
        ldx #CF_BACK
        ldy #CF_BUF
        jsr CF_COMPARE
        cmpa #0
        bne CF_RESTORE_BAD
        ldx #CF_RESTORE_OK
        jsr R_PRINT
        lda CF_FAILED
        cmpa #0
        bne CF_W_FAILED
        ldx #CF_WRITE_OK
        jsr R_PRINT
        jmp MENU
CF_W_FAILED:
        ldx #CF_FAILED_MSG
        jsr R_PRINT
        jmp MENU
CF_RESTORE_BAD:
        jsr CF_REPORT
        ldx #CF_RESTORE_MSG
        jsr R_PRINT
        ldx #CF_BACK
        jsr CF_DUMP
        ; Halt: preserve backup in RAM, do not run destructive RAM tests.
CF_HALT:
        bra CF_HALT
; Prepare with IDENTIFY and user LBA. A=0 success, 1 failure.
CF_PREP:
        jsr CF_INIT
        cmpa #0
        bne CF_PREP_BAD
        ldx #CF_LBA_MSG
        jsr R_PRINT
        lda #0
        sta CF_L0
        sta CF_L1
        sta CF_L2
        sta CF_L3
        lda #7
        sta CF_NUM
CF_LBA_LOOP:
        jsr CF_GET
        ldx #CF_DIGITS
        ldb #0
CF_DIGIT_LOOP:
        cmpa ,x+
        beq CF_DIGIT_OK
        incb
        cmpb #16
        bne CF_DIGIT_LOOP
        bra CF_PREP_BAD
CF_DIGIT_OK:
        stb CF_NIB
        jsr CF_PUTC
        ldb #4
CF_SHIFT:
        asl CF_L0
        rol CF_L1
        rol CF_L2
        rol CF_L3
        decb
        bne CF_SHIFT
        lda CF_L0
        adda CF_NIB
        sta CF_L0
        dec CF_NUM
        bne CF_LBA_LOOP
        jsr CF_NL
        lda #0
        rts
CF_PREP_BAD:
        lda #1
        rts
; select master; no data writes until explicit G confirmation.
CF_INIT:
        jsr CF_READY
        cmpa #0
        bne CF_INIT_BAD
        lda #$E0
        sta IDE_HEAD
        jsr CF_DELAY
        jsr CF_READY
        cmpa #0
        bne CF_INIT_BAD
        lda #1
        sta IDE_ERR
        lda #$EF
        sta IDE_STAT
        jsr CF_DELAY
        jsr CF_IDLE
        cmpa #0
        bne CF_INIT_BAD
        lda #$EC
        sta IDE_STAT
        jsr CF_DELAY
        ldx #CF_BUF
        jsr CF_READ_DATA
        cmpa #0
        bne CF_INIT_BAD
        ldb $1063
        bitb #2
        beq CF_INIT_BAD
        ; preserve LBA28 sector count for every read/write
        lda $1078
        sta $1610
        lda $1079
        sta $1611
        lda $107A
        sta $1612
        lda $107B
        sta $1613
        ; ATA word 83 bits 15:14 = 01 indicates valid support bits.
        lda #0
        sta CF_FLUSH
        lda $10A7
        anda #$C0
        cmpa #$40
        bne CF_INIT_OK
        ldb $10A7
        bitb #$10
        beq CF_INIT_OK
        lda #1
        sta CF_FLUSH
CF_INIT_OK:
        lda #0
        rts
CF_INIT_BAD:
        lda #1
        rts
; check requested LBA < capacity, high byte first
CF_RANGE:
        lda CF_L3
        cmpa $1613
        blo CF_RANGE_OK
        bhi CF_RANGE_BAD
        lda CF_L2
        cmpa $1612
        blo CF_RANGE_OK
        bhi CF_RANGE_BAD
        lda CF_L1
        cmpa $1611
        blo CF_RANGE_OK
        bhi CF_RANGE_BAD
        lda CF_L0
        cmpa $1610
        blo CF_RANGE_OK
CF_RANGE_BAD:
        lda #1
        rts
CF_RANGE_OK:
        lda #0
        rts
CF_SETUP:
        jsr CF_RANGE
        cmpa #0
        bne CF_SETUP_BAD
        jsr CF_READY
        cmpa #0
        bne CF_SETUP_BAD
        lda CF_L3
        adda #$E0
        sta IDE_HEAD
        jsr CF_DELAY
        lda #1
        sta IDE_COUNT
        lda CF_L0
        sta IDE_L0
        lda CF_L1
        sta IDE_L1
        lda CF_L2
        sta IDE_L2
        lda CF_CMD
        sta IDE_STAT
        jsr CF_DELAY
        lda #0
        rts
CF_SETUP_BAD:
        lda #1
        rts
CF_READ_ONE:
        lda #5
        sta CF_STAGE
        lda #$20
        sta CF_CMD
        jsr CF_SETUP
        cmpa #0
        bne CF_READ_BAD
CF_READ_DATA:
        lda #6
        sta CF_STAGE
        jsr CF_DRQ
        cmpa #0
        bne CF_READ_BAD
        lda #1
        sta I9_PHASE
        ldy #512
CF_RD_LOOP:
        lda IDE_DATA
        sta ,x+
        leay -1,y
        bne CF_RD_LOOP
        lda #0
        sta I9_PHASE
        jsr CF_DELAY
        lda #7
        sta CF_STAGE
        jsr CF_IDLE
        cmpa #0
        bne CF_READ_BAD
        rts
CF_READ_BAD:
        jsr CF_CAPTURE
        lda #1
        rts
CF_WRITE_ONE:
        lda #$30
        sta CF_CMD
        lda #1
        sta CF_STAGE
        jsr CF_SETUP
        cmpa #0
        bne CF_WRITE_BAD
        lda #2
        sta CF_STAGE
        jsr CF_DRQ
        cmpa #0
        bne CF_WRITE_BAD
        ldy #512
CF_WR_LOOP:
        lda ,x+
        sta IDE_DATA
        leay -1,y
        bne CF_WR_LOOP
        lda #3
        sta CF_STAGE
        jsr CF_DELAY
        jsr CF_IDLE_LONG
        cmpa #0
        bne CF_WRITE_BAD
        ldx #CF_WRITE_DONE
        jsr R_PRINT
        lda CF_FLUSH
        cmpa #0
        beq CF_WRITE_SKIP
        lda #4
        sta CF_STAGE
        lda #$E7
        sta IDE_STAT
        jsr CF_DELAY
        jsr CF_IDLE_LONG
        cmpa #0
        bne CF_WRITE_BAD
        ldx #CF_FLUSH_OK
        jsr R_PRINT
        bra CF_WRITE_SUCCESS
CF_WRITE_SKIP:
        ldx #CF_FLUSH_SKIP
        jsr R_PRINT
CF_WRITE_SUCCESS:
        lda #0
        rts
CF_WRITE_BAD:
        jsr CF_CAPTURE
        lda #1
        rts
CF_DATA_BAD:
        jsr CF_CAPTURE
        lda #1
        rts
; bounded polling with CMPU, ignore ERR in busy/ready cases. U not X/Y.
CF_READY:
        lda #2
        sta CF_TMP
        bra CF_WAIT_START
CF_IDLE:
        lda #0
        sta CF_TMP
        bra CF_WAIT_START
CF_DRQ:
        lda #8
        sta CF_TMP
CF_WAIT_START:
        ldu #$FFFF
CF_WAIT_LOOP:
        ldb IDE_STAT
        stb CF_LAST
        cmpb #$FF
        beq CF_WAIT_BAD
        cmpb #0
        beq CF_WAIT_BAD
        bitb #$80
        bne CF_WAIT_NEXT
        bitb #$20
        bne CF_WAIT_BAD
        bitb #1
        beq CF_WAIT_NOERR
        lda CF_TMP
        cmpa #2
        bne CF_WAIT_BAD
CF_WAIT_NOERR:
        bitb #$40
        beq CF_WAIT_NEXT
        bitb #8
        beq CF_WAIT_NODRQ
        lda CF_TMP
        cmpa #8
        beq CF_WAIT_OK
        bra CF_WAIT_NEXT
CF_WAIT_NODRQ:
        lda CF_TMP
        cmpa #8
        bne CF_WAIT_OK
CF_WAIT_NEXT:
        leau -1,u
        cmpu #0
        bne CF_WAIT_LOOP
CF_WAIT_BAD:
        lda #1
        rts
CF_WAIT_OK:
        lda #0
        rts
CF_DELAY:
        ; Four status reads (at 3 MHz >400 ns); preserve X/Y.
        ldb IDE_STAT
        ldb IDE_STAT
        ldb IDE_STAT
        ldb IDE_STAT
        rts
CF_COMPARE:
        lda #8
        sta CF_STAGE
        ldu #512
CF_CMP_LOOP:
        lda ,x+
        sta CF_EXPECT
        lda ,y+
        sta CF_ACTUAL
        cmpa CF_EXPECT
        bne CF_CMP_BAD
        leau -1,u
        cmpu #0
        bne CF_CMP_LOOP
        lda #0
        rts
CF_CMP_BAD:
        tfr u,d
        std CF_REMAIN
        jsr CF_CAPTURE
        lda #1
        rts
CF_GET:
        ldb UART_LSR
        bitb #1
        beq CF_GET
        lda UART_THR
        rts
CF_PUTC:
        ldb UART_LSR
        bitb #$20
        beq CF_PUTC
        sta UART_THR
        rts
CF_NL:
        lda #13
        jsr CF_PUTC
        lda #10
        jmp CF_PUTC
CF_HEX:
        sta CF_NIB
        lsra
        lsra
        lsra
        lsra
        jsr CF_HEX_NIB
        lda CF_NIB
        anda #15
CF_HEX_NIB:
        cmpa #10
        blo CF_HEX_DEC
        adda #7
CF_HEX_DEC:
        adda #$30
        jmp CF_PUTC
CF_SHOW_LBA:
        ldx #CF_LBA_OUT
        jsr R_PRINT
        lda CF_L3
        jsr CF_HEX
        lda CF_L2
        jsr CF_HEX
        lda CF_L1
        jsr CF_HEX
        lda CF_L0
        jsr CF_HEX
        jmp CF_NL
CF_DUMP:
        lda #32
        sta CF_ROWS
CF_DUMP_ROW:
        lda #16
        sta CF_COLS
CF_DUMP_BYTE:
        lda ,x+
        jsr CF_HEX
        lda #32
        jsr CF_PUTC
        dec CF_COLS
        bne CF_DUMP_BYTE
        jsr CF_NL
        dec CF_ROWS
        bne CF_DUMP_ROW
        rts
CF_ATA_STRING:
        lda 1,x
        jsr CF_PUTC
        lda ,x
        jsr CF_PUTC
        leax 2,x
        ; compare X with Y by saving Y in temp? use CMPX via transfer Y to D
        pshs d,x
        tfr y,d
        std $1614
        puls d,x
        cmpx $1614
        bne CF_ATA_STRING
        jmp CF_NL
CF_ERROR:
        ldx #CF_ERR_MSG
        jsr R_PRINT
        lda IDE_STAT
        jsr CF_HEX
        ldx #CF_ERR2
        jsr R_PRINT
        lda IDE_ERR
        jsr CF_HEX
        jsr CF_NL
        jmp Z_FAIL
CF_CONFIRM:
        fcc "WRITE"
CF_CONFIRM_END:
CF_DIGITS:
        fcc "0123456789ABCDEF"
CF_ST_MSG:
        fcc "IDE status: $"
        fcb 0
CF_REG_OK:
        fcc "IDE REGISTER TEST PASSED"
        fcb 13,10,0
CF_ID_OK:
        fcc "CF IDENTIFY / 8-bit / LBA28 PASSED"
        fcb 13,10,0
CF_MODEL:
        fcc "Model: "
        fcb 0
CF_SERIAL:
        fcc "Serial: "
        fcb 0
CF_FW:
        fcc "Firmware: "
        fcb 0
CF_CAP:
        fcc "LBA28 sectors (hex): $"
        fcb 0
CF_READ_OK:
        fcc "SECTOR READ PASSED"
        fcb 13,10,0
CF_MULTI_OK:
        fcc "FOUR SECTORS READ TWICE / COMPARED PASSED"
        fcb 13,10,0
CF_WARN:
        fcc "WARNING: use spare CF only. Power loss can corrupt data. Type WRITE (uppercase) to proceed: "
        fcb 0
CF_BACK_OK:
        fcc "Original sector backed up and verified. Writing test pattern..."
        fcb 13,10,0
CF_PATTERN_OK:
        fcc "Test pattern write/read compare PASSED. Restoring original..."
        fcb 13,10,0
CF_PATTERN_BAD:
        fcc "Test pattern FAILED. Attempting restore..."
        fcb 13,10,0
CF_RESTORE_OK:
        fcc "Original sector restored / verified."
        fcb 13,10,0
CF_WRITE_OK:
        fcc "CF WRITE / VERIFY / RESTORE PASSED"
        fcb 13,10,0
CF_RESTORE_MSG:
        fcc "RESTORE FAILED! Backup at RAM $1200-$13FF. Do not reset. Backup hex dump follows."
        fcb 13,10,0
CF_CANCEL_MSG:
        fcc "Write cancelled."
        fcb 13,10,0
CF_LBA_MSG:
        fcc "LBA: 7 uppercase hex digits, no Enter, ESC cancels: "
        fcb 0
CF_LBA_OUT:
        fcc "LBA $"
        fcb 0
CF_ERR_MSG:
        fcc "CF TEST FAILED. Status $"
        fcb 0
CF_ERR2:
        fcc " Error $"
        fcb 0
CF_IDLE_LONG:
        lda #32
        sta CF_RETRY
CF_LONG_LOOP:
        jsr CF_IDLE
        cmpa #0
        beq CF_LONG_OK
        ldb CF_LAST
        cmpb #$FF
        beq CF_LONG_BAD
        cmpb #0
        beq CF_LONG_BAD
        bitb #$80
        bne CF_LONG_NEXT
        bitb #$21
        bne CF_LONG_BAD
CF_LONG_NEXT:
        dec CF_RETRY
        bne CF_LONG_LOOP
CF_LONG_BAD:
        lda #1
        rts
CF_LONG_OK:
        lda #0
        rts
CF_CAPTURE:
        lda IDE_STAT
        sta CF_STSAVE
        lda IDE_ERR
        sta CF_ERRSAVE
        rts
CF_REPORT:
        ldx #CF_STAGE_MSG
        jsr R_PRINT
        lda CF_STAGE
        jsr CF_HEX
        ldx #CF_STATUS_MSG
        jsr R_PRINT
        lda CF_STSAVE
        jsr CF_HEX
        ldx #CF_ERR2
        jsr R_PRINT
        lda CF_ERRSAVE
        jsr CF_HEX
        jsr CF_NL
        lda CF_STAGE
        cmpa #8
        bne CF_REPORT_DONE
        ldx #CF_EXPECT_MSG
        jsr R_PRINT
        lda CF_EXPECT
        jsr CF_HEX
        ldx #CF_ACTUAL_MSG
        jsr R_PRINT
        lda CF_ACTUAL
        jsr CF_HEX
        ldx #CF_REMAIN_MSG
        jsr R_PRINT
        lda CF_REMAIN
        jsr CF_HEX
        lda $1618
        jsr CF_HEX
        jsr CF_NL
CF_REPORT_DONE:
        rts
CF_FLUSH_INFO:
        lda CF_FLUSH
        cmpa #0
        beq CF_INFO_NO
        ldx #CF_SUPPORT_YES
        jmp R_PRINT
CF_INFO_NO:
        ldx #CF_SUPPORT_NO
        jmp R_PRINT
CF_WORDS_MSG:
        fcc "IDENTIFY words 82-87: "
        fcb 0
CF_SUPPORT_YES:
        fcc "FLUSH CACHE supported"
        fcb 13,10,0
CF_SUPPORT_NO:
        fcc "FLUSH CACHE not advertised or validity unknown"
        fcb 13,10,0
CF_WRITE_DONE:
        fcc "WRITE $30 / DRQ / 512 bytes / completion PASS"
        fcb 13,10,0
CF_FLUSH_OK:
        fcc "FLUSH CACHE $E7 PASS"
        fcb 13,10,0
CF_FLUSH_SKIP:
        fcc "FLUSH CACHE SKIPPED (not advertised)"
        fcb 13,10,0
CF_STAGE_MSG:
        fcc "Failure stage $"
        fcb 0
CF_STATUS_MSG:
        fcc " Status $"
        fcb 0
CF_ZERO_MSG:
        fcc "LBA 0 protected. Write cancelled."
        fcb 13,10,0
CF_BACK_DUMP:
        fcc "Save this original sector dump before write:"
        fcb 13,10,0
CF_FAILED_MSG:
        fcc "Test FAILED but original restored."
        fcb 13,10,0
CF_EXPECT_MSG:
        fcc "Expected $"
        fcb 0
CF_ACTUAL_MSG:
        fcc " Actual $"
        fcb 0
CF_REMAIN_MSG:
        fcc " Remaining incl mismatch $"
        fcb 0
; VDP diagnostic routines, ROM mapped in W3 throughout.
VDP_DATA equ $FE98
VDP_CTRL equ $FE99
V_MODE equ $1700
V_EXPECT equ $1701
V_ACTUAL equ $1702
V_LEFT equ $1703
V_COUNT equ $1705
V_DIV equ $1706
V_TICKS equ $1707
V_STRAY equ $1708
V_R1 equ $1709
V_VALID equ $170A
V_INPUT equ $170B
V_VALUE equ $170C
V_HIGH equ $170D
        org $F600
VDP_DISPATCH:
        cmpa #$49
        beq V_I
        cmpa #$69
        beq V_I
        cmpa #$4A
        beq V_J
        cmpa #$6A
        beq V_J
        cmpa #$4B
        beq V_K
        cmpa #$6B
        beq V_K
        cmpa #$4C
        beq V_L
        cmpa #$6C
        beq V_L
        jmp V_MORE_DISPATCH
V_I:
        jmp V_RAM
V_J:
        jmp V_TEXT
V_K:
        jmp V_POLL
V_L:
        jmp V_IRQ
; >= 24 us at 3MHz, preserves registers and flags.
V_DELAY:
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        orcc #0
        rts
; A=value, B=register number encoded as $80..$87.
V_REG:
        sta V_VALUE
        cmpb #$81
        bne V_REG_OTHER
        sta V_R1
        lda #$A5
        sta V_VALID
V_REG_OTHER:
        lda VDP_CTRL
        jsr V_DELAY
        lda V_VALUE
        sta VDP_CTRL
        jsr V_DELAY
        stb VDP_CTRL
        jmp V_DELAY
V_INIT:
        orcc #$50
        lda VDP_CTRL
        jsr V_DELAY
        lda #$80
        ldb #$81
        jsr V_REG
        lda #0
        ldb #$80
        jsr V_REG
        lda #6
        ldb #$82
        jsr V_REG
        lda #$80
        ldb #$83
        jsr V_REG
        lda #0
        ldb #$84
        jsr V_REG
        lda #$36
        ldb #$85
        jsr V_REG
        lda #7
        ldb #$86
        jsr V_REG
        lda #$F4
        ldb #$87
        jsr V_REG
        lda VDP_CTRL
        jmp V_DELAY
; A=high byte (with write flag if needed), B=low byte.
V_ADDR:
        stb VDP_CTRL
        jsr V_DELAY
        sta VDP_CTRL
        jmp V_DELAY
V_WRITE:
        sta VDP_DATA
        jmp V_DELAY
V_READ:
        lda VDP_DATA
        jmp V_DELAY
V_STATUS:
        lda VDP_CTRL
        jmp V_DELAY
V_RAM:
        jsr V_INIT
        ldx #V_RAM_MSG
        jsr R_PRINT
        lda #0
        sta V_MODE
V_PASS_LOOP:
        lda #$40
        ldb #0
        jsr V_ADDR
        ldy #$4000
V_FILL_LOOP:
        jsr V_PATTERN
        jsr V_WRITE
        leay -1,y
        bne V_FILL_LOOP
        lda #0
        ldb #0
        jsr V_ADDR
        ldy #$4000
V_VERIFY_LOOP:
        jsr V_PATTERN
        sta V_EXPECT
        jsr V_READ
        sta V_ACTUAL
        cmpa V_EXPECT
        bne V_RAM_BAD
        leay -1,y
        bne V_VERIFY_LOOP
        ldx #V_PASS_MSG
        jsr R_PRINT
        lda V_MODE
        jsr CF_HEX
        jsr CF_NL
        inc V_MODE
        lda V_MODE
        cmpa #6
        bne V_PASS_LOOP
        ldx #V_RAM_OK
        jsr R_PRINT
        jmp MENU
V_RAM_BAD:
        tfr y,d
        std V_LEFT
        ldx #V_BAD_MSG
        jsr R_PRINT
        lda V_MODE
        jsr CF_HEX
        ldx #V_LEFT_MSG
        jsr R_PRINT
        lda V_LEFT
        jsr CF_HEX
        lda $1704
        jsr CF_HEX
        ldx #V_EXP_MSG
        jsr R_PRINT
        lda V_EXPECT
        jsr CF_HEX
        ldx #V_ACT_MSG
        jsr R_PRINT
        lda V_ACTUAL
        jsr CF_HEX
        jsr CF_NL
        jmp MENU
V_PATTERN:
        lda V_MODE
        cmpa #0
        beq V_P00
        cmpa #1
        beq V_PFF
        cmpa #2
        beq V_P55
        cmpa #3
        beq V_PAA
        cmpa #4
        beq V_PHI
        tfr y,d
        tfr b,a
        rts
V_PHI:
        tfr y,d
        rts
V_P00:
        lda #0
        rts
V_PFF:
        lda #$FF
        rts
V_P55:
        lda #$55
        rts
V_PAA:
        lda #$AA
        rts
V_TEXT:
        jsr V_INIT
        lda #$40
        ldb #0
        jsr V_ADDR
        ldx #V_FONT
        ldy #$0080
V_FONT_LOOP:
        lda ,x+
        jsr V_WRITE
        leay -1,y
        bne V_FONT_LOOP
        lda #$58
        ldb #0
        jsr V_ADDR
        ldy #960
V_CLEAR_LOOP:
        lda #0
        jsr V_WRITE
        leay -1,y
        bne V_CLEAR_LOOP
        lda #$59
        ldb #$A4
        jsr V_ADDR
        ldx #V_NAME
V_NAME_LOOP:
        lda ,x+
        cmpa #$FF
        beq V_DISPLAY
        jsr V_WRITE
        bra V_NAME_LOOP
V_DISPLAY:
        lda #0
        ldb #0
        jsr V_ADDR
        ldx #V_FONT
        ldy #128
V_FONT_CHECK:
        jsr V_READ
        cmpa ,x+
        bne V_TEXT_BAD
        leay -1,y
        bne V_FONT_CHECK
        lda #$19
        ldb #$A4
        jsr V_ADDR
        ldx #V_NAME
        ldy #17
V_NAME_CHECK:
        jsr V_READ
        cmpa ,x+
        bne V_TEXT_BAD
        leay -1,y
        bne V_NAME_CHECK
        lda #$D0
        ldb #$81
        jsr V_REG
        lda #$F4
        ldb #$87
        jsr V_REG
        ldx #V_TEXT_MSG
        jsr R_PRINT
        jmp MENU
V_TEXT_BAD:
        ldx #V_TEXT_FAIL
        jsr R_PRINT
        jmp MENU
; Poll both edges, reject floating $FF and never wait forever.
V_POLL:
        jsr V_QUIET
        ldx #V_POLL_MSG
        jsr R_PRINT
        lda #60
        sta V_COUNT
V_POLL_LOOP:
        ldy #$FFFF
V_CLEAR:
        jsr V_STATUS
        anda #$80
        beq V_CLEAR_OK
        leay -1,y
        bne V_CLEAR
        jmp V_POLL_BAD
V_CLEAR_OK:
        ldy #$FFFF
V_SET:
        jsr V_STATUS
        anda #$80
        bne V_SET_OK
        leay -1,y
        bne V_SET
        jmp V_POLL_BAD
V_SET_OK:
        dec V_COUNT
        bne V_POLL_LOOP
        ldx #V_POLL_OK
        jsr R_PRINT
        jmp MENU
V_POLL_BAD:
        ldx #V_POLL_FAIL
        jsr R_PRINT
        jmp MENU
; IRQ only on explicit confirmation. ROM IRQ vector at FFF8.
V_IRQ:
        ldx #V_IRQ_WARN
        jsr R_PRINT
        jsr CF_GET
        cmpa #$59
        beq V_IRQ_START
        jmp MENU
V_IRQ_START:
        lda #0
        sta I9_ACTIVE
        jsr V_QUIET
        lda #0
        sta V_COUNT
        sta V_DIV
        sta V_TICKS
        sta V_STRAY
        ; Clear pending status before enable.
        jsr V_STATUS
        lda V_R1
        ora #$20
        ldb #$81
        jsr V_REG
        andcc #$EF
        ldu #16
V_WATCH_OUTER:
        ldy #$FFFF
V_WATCH:
        lda V_STRAY
        bne V_IRQ_END
        lda V_COUNT
        cmpa #60
        beq V_IRQ_END
        leay -1,y
        bne V_WATCH
        leau -1,u
        cmpu #0
        bne V_WATCH_OUTER
V_IRQ_END:
        orcc #$50
        lda V_R1
        anda #$DF
        ldb #$81
        jsr V_REG
        jsr V_STATUS
        ldx #V_IRQ_COUNTS
        jsr R_PRINT
        lda V_COUNT
        jsr CF_HEX
        ldx #V_TICK_MSG
        jsr R_PRINT
        lda V_TICKS
        jsr CF_HEX
        ldx #V_STRAY_MSG
        jsr R_PRINT
        lda V_STRAY
        jsr CF_HEX
        ldx #V_DIV_MSG
        jsr R_PRINT
        lda V_DIV
        jsr CF_HEX
        jsr CF_NL
        lda V_STRAY
        bne V_IRQ_BAD_STRAY
        lda V_COUNT
        cmpa #60
        bne V_IRQ_BAD_TIME
        lda V_TICKS
        cmpa #10
        bne V_IRQ_BAD_COUNT
        lda V_DIV
        bne V_IRQ_BAD_COUNT
        cmps #$C000
        bne V_IRQ_BAD_STACK
        ldx #V_IRQ_OK
        jsr R_PRINT
        jmp MENU
V_IRQ_BAD_STRAY:
        ldx #V_ERR_STRAY
        bra V_IRQ_BAD
V_IRQ_BAD_TIME:
        ldx #V_ERR_TIME
        bra V_IRQ_BAD
V_IRQ_BAD_COUNT:
        ldx #V_ERR_COUNT
        bra V_IRQ_BAD
V_IRQ_BAD_STACK:
        lds #$C000
        ldx #V_ERR_STACK
V_IRQ_BAD:
        jsr R_PRINT
        jmp MENU
V_IRQ_HANDLER:
        lda VDP_CTRL
        anda #$80
        beq V_IRQ_UNEXPECTED
        inc V_COUNT
        inc V_DIV
        lda V_DIV
        cmpa #6
        bne V_IRQ_CHECK
        lda #0
        sta V_DIV
        inc V_TICKS
V_IRQ_CHECK:
        lda V_COUNT
        cmpa #60
        beq V_IRQ_MASK
        rti
V_IRQ_UNEXPECTED:
        inc V_STRAY
V_IRQ_MASK:
        ; Set I in stacked CC so a stuck/shared IRQ cannot livelock.
        lda ,s
        ora #$10
        sta ,s
        rti
V_RAM_MSG:
        fcc "VDP 16KB VRAM test (destructive), display blanked"
        fcb 13,10,0
V_PASS_MSG:
        fcc "VRAM pattern PASS $"
        fcb 0
V_RAM_OK:
        fcc "VDP VRAM TEST PASSED (16KB, 6 patterns)"
        fcb 13,10,0
V_BAD_MSG:
        fcc "VRAM FAIL pattern $"
        fcb 0
V_LEFT_MSG:
        fcc " remaining $"
        fcb 0
V_EXP_MSG:
        fcc " expected $"
        fcb 0
V_ACT_MSG:
        fcc " actual $"
        fcb 0
V_TEXT_FAIL:
        fcc "VDP text test FAILED: font/name readback mismatch"
        fcb 13,10,0
V_TEXT_MSG:
        fcc "VDP text test: look for RCBUS 6809 VDP OK (white on blue)."
        fcb 13,10,0
V_POLL_MSG:
        fcc "Polling 60 VBlank events (IRQ disabled)..."
        fcb 13,10,0
V_POLL_OK:
        fcc "VBLANK POLLING PASSED (60 events, not frequency measured)"
        fcb 13,10,0
V_POLL_FAIL:
        fcc "VBLANK POLLING FAILED (timeout/stuck status)"
        fcb 13,10,0
V_IRQ_WARN:
        fcc "IRQ wiring verified? INT not NMI, shared line isolated. Type Y to test: "
        fcb 0
V_IRQ_COUNTS:
        fcc "IRQ events (hex) $"
        fcb 0
V_TICK_MSG:
        fcc " ticks $"
        fcb 0
V_STRAY_MSG:
        fcc " stray $"
        fcb 0
V_IRQ_OK:
        fcc "VDP IRQ / DIVIDE BY 6 PASSED (60 events, 10 ticks)"
        fcb 13,10,0
V_DIV_MSG:
        fcc " remainder $"
        fcb 0
V_ERR_STRAY:
        fcc "VDP IRQ TEST FAILED: unexpected IRQ"
        fcb 13,10,0
V_ERR_TIME:
        fcc "VDP IRQ TEST FAILED: timeout"
        fcb 13,10,0
V_ERR_COUNT:
        fcc "VDP IRQ TEST FAILED: divider mismatch"
        fcb 13,10,0
V_ERR_STACK:
        fcc "VDP IRQ TEST FAILED: stack mismatch"
        fcb 13,10,0
V_FONT:
        fcb $00,$00,$00,$00,$00,$00,$00,0
        fcb $F0,$88,$88,$F0,$A0,$90,$88,0
        fcb $78,$80,$80,$80,$80,$80,$78,0
        fcb $F0,$88,$88,$F0,$88,$88,$F0,0
        fcb $88,$88,$88,$88,$88,$88,$70,0
        fcb $78,$80,$80,$70,$08,$08,$F0,0
        fcb $70,$80,$80,$F0,$88,$88,$70,0
        fcb $70,$88,$88,$70,$88,$88,$70,0
        fcb $70,$88,$98,$A8,$C8,$88,$70,0
        fcb $70,$88,$88,$78,$08,$08,$70,0
        fcb $88,$88,$88,$88,$50,$50,$20,0
        fcb $F0,$88,$88,$88,$88,$88,$F0,0
        fcb $F0,$88,$88,$F0,$80,$80,$80,0
        fcb $70,$88,$88,$88,$88,$88,$70,0
        fcb $88,$90,$A0,$C0,$A0,$90,$88,0
        fcb $00,$00,$00,$00,$00,$00,$00,0
V_NAME:
        fcb 1,2,3,4,5,0,6,7,8,9,0,10,11,12,0,13,14,$FF
V_BYTE:
        jsr V_NIB
        cmpa #$FF
        beq V_BYTE_BAD
        sta V_HIGH
        asl V_HIGH
        asl V_HIGH
        asl V_HIGH
        asl V_HIGH
        jsr V_NIB
        cmpa #$FF
        beq V_BYTE_BAD
        adda V_HIGH
        ldb #0
        rts
V_BYTE_BAD:
        ldb #1
        rts
V_MANUAL:
        orcc #$50
        ldx #V_MAN_MSG
        jsr R_PRINT
        jsr V_NIB
        cmpa #7
        bhi V_INPUT_BAD
        adda #$80
        sta V_INPUT
        jsr V_BYTE
        cmpb #0
        bne V_INPUT_BAD
        ldb V_INPUT
        ; Manual writes never enable external IRQ.
        cmpb #$81
        bne V_MAN_GO
        anda #$DF
V_MAN_GO:
        jsr V_REG
        ldx #V_MAN_OK
        jsr R_PRINT
        jmp MENU
V_DUMP:
        orcc #$50
        ldx #V_DUMP_MSG
        jsr R_PRINT
        jsr V_BYTE
        cmpb #0
        bne V_INPUT_BAD
        cmpa #$3F
        bhi V_INPUT_BAD
        sta V_INPUT
        jsr V_BYTE
        cmpb #0
        bne V_INPUT_BAD
        tfr a,b
        lda V_INPUT
        jsr V_ADDR
        lda #4
        sta V_INPUT
V_DUMP_ROW:
        ldy #16
V_DUMP_CELL:
        jsr V_READ
        jsr CF_HEX
        lda #$20
        jsr CF_PUTC
        leay -1,y
        bne V_DUMP_CELL
        jsr CF_NL
        dec V_INPUT
        bne V_DUMP_ROW
        jmp MENU
V_INPUT_BAD:
        ldx #V_INPUT_MSG
        jsr R_PRINT
        jmp MENU
V_COLORS:
        fcb 6,2,4,15,1,$FF
V_BAR_COLORS:
        fcb $F1,$A1,$21,$71,$61,$D1,$41,$11
        org $E290
V_BACK_MSG:
        fcc "Backdrop test: red green blue white black. Any key next, ESC exit. Color $"
        fcb 0
V_BAR_MSG:
        fcc "Graphics I: 8 vertical color bars, white to black. Inspect display."
        fcb 13,10,0
V_MAN_MSG:
        fcc "VDP register (0-7) then 2 hex digits, no Enter. R1 IRQ masked: "
        fcb 0
V_MAN_OK:
        fcc "Register write issued (write-only, inspect display)."
        fcb 13,10,0
V_DUMP_MSG:
        fcc "VRAM 4 hex address digits 0000-3FFF, no Enter (64 bytes): "
        fcb 13,10,0
V_INPUT_MSG:
        fcc "Invalid input or cancelled."
        fcb 13,10,0
        org $EF00
V_MORE_DISPATCH:
        anda #$DF
        cmpa #$4D
        bne V_MORE_N
        jmp V_BACKDROP
V_MORE_N:
        cmpa #$4E
        bne V_MORE_O
        jmp V_BARS
V_MORE_O:
        cmpa #$4F
        bne V_MORE_P
        jmp V_MANUAL
V_MORE_P:
        cmpa #$50
        bne V_MORE_END
        jmp V_DUMP
V_MORE_END:
        jmp Z_DISPATCH
; Keep known display mode and colors for K/L, disable IRQ only.
V_QUIET:
        orcc #$50
        lda V_VALID
        cmpa #$A5
        beq V_QUIET_KNOWN
        jmp V_INIT
V_QUIET_KNOWN:
        lda V_R1
        anda #$DF
        ldb #$81
        jmp V_REG
; Test only backdrop, independent of VRAM.
V_BACKDROP:
        jsr V_INIT
        ldx #V_BACK_MSG
        jsr R_PRINT
        ldx #V_COLORS
V_BACK_LOOP:
        lda ,x+
        cmpa #$FF
        bne V_BACK_COLOR
        ldx #V_COLORS
        bra V_BACK_LOOP
V_BACK_COLOR:
        ldb #$87
        jsr V_REG
        lda V_VALUE
        jsr CF_HEX
        jsr CF_NL
        jsr CF_GET
        cmpa #27
        bne V_BACK_LOOP
        jmp MENU
; Graphics I: 8 character groups, solid patterns, 4 columns per color.
V_BARS:
        jsr V_INIT
        lda #$40
        ldb #0
        jsr V_ADDR
        ldy #512
V_BAR_PATTERN:
        lda #$FF
        jsr V_WRITE
        leay -1,y
        bne V_BAR_PATTERN
        lda #$60
        ldb #0
        jsr V_ADDR
        ldx #V_BAR_COLORS
        ldy #8
V_BAR_COLOR:
        lda ,x+
        jsr V_WRITE
        leay -1,y
        bne V_BAR_COLOR
        lda #$58
        ldb #0
        jsr V_ADDR
        lda #24
        sta V_INPUT
V_BAR_ROW:
        lda #0
        sta V_HIGH
V_BAR_GROUP:
        ldy #4
V_BAR_CELL:
        lda V_HIGH
        jsr V_WRITE
        leay -1,y
        bne V_BAR_CELL
        lda V_HIGH
        adda #8
        sta V_HIGH
        cmpa #64
        bne V_BAR_GROUP
        dec V_INPUT
        bne V_BAR_ROW
        ; Disable sprites with terminator at R5=$36 -> $1B00.
        lda #$5B
        ldb #0
        jsr V_ADDR
        lda #$D0
        jsr V_WRITE
        lda #$C0
        ldb #$81
        jsr V_REG
        lda #$01
        ldb #$87
        jsr V_REG
        ldx #V_BAR_MSG
        jsr R_PRINT
        jmp MENU
; Hex nibble input, A=0..15 or FF on invalid/ESC.
V_NIB:
        jsr CF_GET
        ldx #CF_DIGITS
        ldb #0
V_NIB_LOOP:
        cmpa ,x+
        beq V_NIB_OK
        incb
        cmpb #16
        bne V_NIB_LOOP
        lda #$FF
        rts
V_NIB_OK:
        tfr b,a
        rts
; Read two uppercase hex digits. A=byte, B=0 success / 1 invalid.
; v1.0 command echo and opt-in automatic IRQ suite.
Z_ACTIVE equ $1815
Z_OK equ $1816
Z_BAD equ $1817
Z_KEY equ $1818
        org $FF00
Z_COMMAND:
        lda #0
        sta Z_ACTIVE
        lda UART_THR
        sta Z_KEY
        cmpa #$31
        blo Z_CMD_RET
        cmpa #$39
        bls Z_CMD_ECHO
        anda #$DF
        cmpa #$41
        blo Z_CMD_RET
        cmpa #$5A
        bhi Z_CMD_RET
Z_CMD_ECHO:
        jsr CF_PUTC
        jsr CF_NL
Z_CMD_RET:
        lda Z_KEY
        rts
Z_DISPATCH:
        cmpa #$5A
        beq Z_START
        jmp I9_DISPATCH
Z_START:
        ldx #Z_WARN
        jsr R_PRINT
        jsr CF_GET
        cmpa #$59
        beq Z_CONFIRM_OK
        jmp MENU
Z_CONFIRM_OK:
        lda #0
        sta Z_OK
        sta Z_BAD
        lda #1
        sta Z_ACTIVE
        lda #$53
        bra Z_RUN
Z_PASS:
        lda Z_ACTIVE
        bne Z_PASS_AUTO
        jmp MENU
Z_PASS_AUTO:
        inc Z_OK
        bra Z_NEXT
Z_FAIL:
        lda Z_ACTIVE
        bne Z_FAIL_AUTO
        jmp MENU
Z_FAIL_AUTO:
        inc Z_BAD
Z_NEXT:
        lda I9_MODE
        cmpa #$53
        bne Z_NEXT_U
        lda #$55
        bra Z_RUN
Z_NEXT_U:
        cmpa #$55
        bne Z_NEXT_V
        lda #$56
        bra Z_RUN
Z_NEXT_V:
        cmpa #$56
        bne Z_NEXT_W
        lda #$57
        bra Z_RUN
Z_NEXT_W:
        cmpa #$57
        bne Z_SUMMARY
        lda #$59
Z_RUN:
        sta I9_MODE
        ldx #Z_TEST
        jsr R_PRINT
        lda I9_MODE
        jsr CF_PUTC
        jsr CF_NL
        jmp I9_BEGIN
Z_SUMMARY:
        lda #0
        sta Z_ACTIVE
        ldx #Z_SUM_MSG
        jsr R_PRINT
        lda Z_OK
        jsr CF_HEX
        ldx #Z_BAD_MSG
        jsr R_PRINT
        lda Z_BAD
        jsr CF_HEX
        jsr CF_NL
        ldx #Z_SKIP_MSG
        jsr R_PRINT
        jmp MENU
        org $E160
Z_WARN:
        fcc "Z: S/U/V/W/Y. RAM overwritten; CF read only. Verify shared INT. Type Y: "
        fcb 0
Z_TEST:
        fcc "AUTO TEST "
        fcb 0
Z_SUM_MSG:
        fcc "AUTO IRQ SUMMARY (hex): PASS="
        fcb 0
Z_BAD_MSG:
        fcc " FAIL="
        fcb 0
Z_SKIP_MSG:
        fcc "SKIP: other menus (manual; G writes CF). X long test separate."
        fcb 13,10,0
        org $FFF8
        fdb I9_VECTOR
        org $FFFE
        fdb RESET
