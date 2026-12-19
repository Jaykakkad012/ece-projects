; Heart rate monitor, AT89C51 @ 11.0592 MHz (Keil A51)
; Pulses on INT0 (P3.2), 5 s window from Timer0, BPM on UART at 9600 8-N-1

CNT      EQU 30H
TICKS    EQU 31H

         ORG 0000H
         LJMP MAIN

         ORG 0003H                    ; INT0 ISR placed inline
         INC CNT
         RETI

         ORG 000BH                    ; Timer0 ISR placed inline
         MOV TH0,#4CH
         MOV TL0,#00H
         DJNZ TICKS,T0X               ; 100 ticks -> stop timer
         CLR TR0
T0X:     RETI

         ORG 0040H
MAIN:
         MOV SP,#5FH
         MOV TMOD,#21H
         MOV TH0,#4CH
         MOV TL0,#00H
         MOV TH1,#0FDH
         MOV TL1,#0FDH
         MOV SCON,#50H
         SETB TR1

         MOV DPTR,#MSG
         ACALL PRINTS

         SETB IT0
         MOV IE,#03H                  ; EX0 + ET0 (EA is toggled below)

START:
         MOV CNT,#00H
         MOV TICKS,#100
         SETB EA
         SETB TR0
         JB TR0,$                     ; ISR clears TR0 after 100 ticks
         CLR EA

         MOV A,CNT                    ; BPM = CNT * 12
         MOV B,#12
         MUL AB
         MOV R5,A                     ; R4:R5 = BPM
         MOV R4,B

         MOV DPTR,#BPMTXT
         ACALL PRINTS

         MOV R2,#03H                  ; print 4 digits: 1000,100,10,1
         MOV R3,#0E8H
         ACALL DIGIT
         MOV R2,#00H
         MOV R3,#64H
         ACALL DIGIT
         MOV R3,#0AH
         ACALL DIGIT
         MOV R3,#01H
         ACALL DIGIT

         MOV A,CNT                     ; classify directly on CNT
         MOV DPTR,#HIGHTXT
         CJNE A,#9,S1                  ; CNT>=9      <=> BPM>=100
S1:      JNC PR
         MOV DPTR,#LOWTXT
         CJNE A,#6,S2                  ; CNT<6       <=> BPM<61
S2:      JC PR
         MOV DPTR,#NORMALTXT
PR:      ACALL PRINTS
         SJMP START

; R4:R5 -= R2:R3 repeatedly, print the count as an ASCII digit
DIGIT:
         MOV R6,#30H

DG1:
         MOV A,R5
         CLR C
         SUBB A,R3
         MOV R7,A

         MOV A,R4
         SUBB A,R2
         JC DG2

         MOV R4,A
         MOV A,R7
         MOV R5,A

         INC R6
         SJMP DG1

DG2:
         MOV A,R6

SEND:
         MOV SBUF,A
         JNB TI,$
         CLR TI

RETN:
         RET

PRINTS:
         CLR A
         MOVC A,@A+DPTR
         JZ RETN

         ACALL SEND
         INC DPTR
         SJMP PRINTS

MSG:
         DB 0DH,0AH,"HEART RATE MONITOR",0DH,0AH,0

BPMTXT:
         DB "BPM=",0

NORMALTXT:
         DB 0DH,0AH," NORMAL",0DH,0AH,0

LOWTXT:
         DB 0DH,0AH," LOW",0DH,0AH,0

HIGHTXT:
         DB 0DH,0AH," HIGH",0DH,0AH,0

         END
