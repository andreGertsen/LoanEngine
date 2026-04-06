       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOANCALC.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INPUT-FILE ASSIGN TO LOANDATA.
           SELECT OUTPUT-FILE ASSIGN TO LOANOUT.

       DATA DIVISION.
       FILE SECTION.
       FD INPUT-FILE.
       01 INPUT-FILE-RECORD.
           05 INPUT-FILE-LOANTYPE     PIC X(7).
           05 INPUT-FILE-TERMS        PIC 9(3).
           05 INPUT-FILE-PRINCIPAL    PIC 9(9)v9(4).
           05 INPUT-FILE-INTEREST     PIC 9(3)v9(4).
           05 FILLER PIC X(50).


       FD OUTPUT-FILE.
       01  OUTPUT-FILE-RECORD.
           05 OUTPUT-FILE-TERMS                   PIC X(3).
           05 OUTPUT-FILE-OPENING-BALANCE         PIC X(15).
           05 OUTPUT-FILE-INTEREST-PAYMENT        PIC X(15).
           05 OUTPUT-FILE-PRINCIPAL-PAYMENT       PIC X(15).
           05 OUTPUT-FILE-TOTAL-PAYMENT           PIC X(15).
           05 OUTPUT-FILE-CLOSING-BALANCE         PIC X(15).
           05 FILLER PIC X(2).

       WORKING-STORAGE SECTION.
       01  WS-TERMS-DONE           PIC 9(3)      VALUE 0.
       01  WS-OPENING-BALANCE      PIC 9(9)v9(4) VALUE 0.
       01  WS-PRINCIPAL-PAYMENT    PIC 9(9)V9(4) VALUE 0.
       01  WS-INTEREST-PAYMENT     PIC 9(9)v9(4) VALUE 0.
       01  WS-TOTAL-PAYMENT        PIC 9(9)v9(4) VALUE 0.
       01  WS-CLOSING-BALANCE      PIC 9(9)V9(4) VALUE 0.


      *------------------------------------------
      * VARIABLER TIL UDPRINTNING
      *------------------------------------------

       01  WS-OPENING-BALANCE-OUT     PIC ZZZZZZZZ9.9999.
       01  WS-PRINCIPAL-PAYMENT-OUT   PIC ZZZZZZZZ9.9999.
       01  WS-INTEREST-PAYMENT-OUT    PIC ZZZZZZZZ9.9999.
       01  WS-TOTAL-PAYMENT-OUT       PIC ZZZZZZZZ9.9999.
       01  WS-CLOSING-BALANCE-OUT     PIC ZZZZZZZZ9.9999.

       PROCEDURE DIVISION.

           OPEN INPUT INPUT-FILE
           OPEN OUTPUT OUTPUT-FILE

           READ INPUT-FILE
           AT END
              DISPLAY "NO RECORD FOUND"

           END-READ

      * ----------------------------------------
      * | TJEK LÅN TYPE
      * ----------------------------------------
           IF INPUT-FILE-LOANTYPE = "annuity"
              PERFORM ANNUITY-LOAN
              END-IF.
           IF INPUT-FILE-LOANTYPE = "bullet "
              PERFORM BULLET-LOAN
              END-IF.
           IF INPUT-FILE-LOANTYPE = "series "
              PERFORM SERIES-LOAN
              END-IF.

      * -----------------------------------------
      * | BULLET LOAN
      * -----------------------------------------
       BULLET-LOAN.
           DISPLAY "YOU PICKED BULLET LOAN".

           PERFORM UNTIL WS-TERMS-DONE = INPUT-FILE-TERMS
      *       > ADD TERM <
              ADD 1 TO WS-TERMS-DONE
              DISPLAY "Term: " WS-TERMS-DONE
              MOVE WS-TERMS-DONE TO OUTPUT-FILE-TERMS

      *       > OPENING BALANCE <
              COMPUTE WS-OPENING-BALANCE = INPUT-FILE-PRINCIPAL -
                 WS-PRINCIPAL-PAYMENT
              DISPLAY "Opening balance: " WS-OPENING-BALANCE
              MOVE WS-OPENING-BALANCE TO WS-OPENING-BALANCE-OUT
              MOVE WS-OPENING-BALANCE-OUT TO OUTPUT-FILE-OPENING-BALANCE

      *       > INTEREST RATE <
              COMPUTE WS-INTEREST-PAYMENT =
              WS-OPENING-BALANCE * INPUT-FILE-INTEREST / 100
              DISPLAY "Interest payment:" WS-INTEREST-PAYMENT
              MOVE WS-INTEREST-PAYMENT TO WS-INTEREST-PAYMENT-OUT
              MOVE WS-INTEREST-PAYMENT-OUT
                 TO OUTPUT-FILE-INTEREST-PAYMENT

      *       > PRINCIPAL PAYMENT <
              IF WS-TERMS-DONE = INPUT-FILE-TERMS
                 ADD INPUT-FILE-PRINCIPAL TO WS-PRINCIPAL-PAYMENT
                 DISPLAY "Principal payment: " WS-PRINCIPAL-PAYMENT
                 MOVE WS-PRINCIPAL-PAYMENT TO WS-PRINCIPAL-PAYMENT-OUT
                 MOVE WS-PRINCIPAL-PAYMENT-OUT TO
                    OUTPUT-FILE-PRINCIPAL-PAYMENT

              ELSE
                 DISPLAY "Principal payment: " WS-PRINCIPAL-PAYMENT
                    MOVE WS-PRINCIPAL-PAYMENT TO
                       WS-PRINCIPAL-PAYMENT-OUT
                    MOVE WS-PRINCIPAL-PAYMENT-OUT TO
                       OUTPUT-FILE-PRINCIPAL-PAYMENT
                 END-IF

      *       > TOTAL PAYMENT <
              COMPUTE WS-TOTAL-PAYMENT = WS-PRINCIPAL-PAYMENT +
                 WS-INTEREST-PAYMENT
              DISPLAY "Total payment: " WS-TOTAL-PAYMENT
              MOVE WS-TOTAL-PAYMENT TO WS-TOTAL-PAYMENT-OUT
              MOVE WS-TOTAL-PAYMENT-OUT TO OUTPUT-FILE-TOTAL-PAYMENT

      *       > CLOSING BALANCE <
              COMPUTE WS-CLOSING-BALANCE = WS-OPENING-BALANCE -
                 WS-PRINCIPAL-PAYMENT
              DISPLAY "Closing balance: " WS-CLOSING-BALANCE
              MOVE WS-CLOSING-BALANCE TO WS-CLOSING-BALANCE-OUT
              MOVE WS-CLOSING-BALANCE-OUT TO OUTPUT-FILE-CLOSING-BALANCE

              DISPLAY "-----------------"
              WRITE OUTPUT-FILE-RECORD
              END-PERFORM.

              CLOSE OUTPUT-FILE.
              CLOSE INPUT-FILE.

           STOP RUN.

      * ----------------------------------------
      * | SERIES
      * ----------------------------------------
       SERIES-LOAN.
           DISPLAY "YOU PICKED SERIES LOAN".

      *    > CALCULATE TOTAL PAYENT BEFORE LOOP
           COMPUTE WS-TOTAL-PAYMENT = INPUT-FILE-PRINCIPAL /
              INPUT-FILE-TERMS

           PERFORM UNTIL WS-TERMS-DONE = INPUT-FILE-TERMS
      *       > ADD TERM <
              ADD 1 TO WS-TERMS-DONE
              DISPLAY "Terms: " WS-TERMS-DONE
              MOVE WS-TERMS-DONE TO OUTPUT-FILE-TERMS

      *       > OPENING BALANCE <
              IF WS-TERMS-DONE = 1
                 MOVE INPUT-FILE-PRINCIPAL TO WS-OPENING-BALANCE
                 DISPLAY "Opening balance: " WS-OPENING-BALANCE
                 END-IF
               IF WS-TERMS-DONE > 1
                 MOVE WS-CLOSING-BALANCE TO WS-OPENING-BALANCE
                 DISPLAY "Opening balance: " WS-OPENING-BALANCE
                 END-IF
              MOVE WS-OPENING-BALANCE TO WS-OPENING-BALANCE-OUT
              MOVE WS-OPENING-BALANCE-OUT TO OUTPUT-FILE-OPENING-BALANCE

      *       > INTEREST RATE <
              COMPUTE WS-INTEREST-PAYMENT = WS-OPENING-BALANCE / 100 *
                 INPUT-FILE-INTEREST
                 DISPLAY "Interest payment: " WS-INTEREST-PAYMENT
              MOVE WS-INTEREST-PAYMENT TO WS-INTEREST-PAYMENT-OUT
              MOVE WS-INTEREST-PAYMENT-OUT
                 TO OUTPUT-FILE-INTEREST-PAYMENT

      *       > PRINCIPAL PAYMENT <
                 COMPUTE WS-PRINCIPAL-PAYMENT = INPUT-FILE-PRINCIPAL /
                    INPUT-FILE-TERMS
                 DISPLAY "Principal payment: " WS-PRINCIPAL-PAYMENT
                 MOVE WS-PRINCIPAL-PAYMENT TO WS-PRINCIPAL-PAYMENT-OUT
                 MOVE WS-PRINCIPAL-PAYMENT-OUT TO
                    OUTPUT-FILE-PRINCIPAL-PAYMENT


      *      > TOTAL PAYMENT <
               COMPUTE WS-TOTAL-PAYMENT =
                 WS-PRINCIPAL-PAYMENT + WS-INTEREST-PAYMENT
               DISPLAY "total paymen : " WS-TOTAL-PAYMENT
               MOVE WS-TOTAL-PAYMENT TO WS-TOTAL-PAYMENT-OUT
               MOVE WS-TOTAL-PAYMENT-OUT TO OUTPUT-FILE-TOTAL-PAYMENT

      *      > CLOSING BALANCE
              IF WS-TERMS-DONE  = 1
                 MOVE INPUT-FILE-PRINCIPAL TO WS-CLOSING-BALANCE
                 COMPUTE WS-CLOSING-BALANCE = WS-CLOSING-BALANCE -
                    WS-PRINCIPAL-PAYMENT
                 END-IF
              IF WS-TERMS-DONE > 1
                 COMPUTE WS-CLOSING-BALANCE = WS-CLOSING-BALANCE -
                 WS-PRINCIPAL-PAYMENT
                 END-IF
              DISPLAY "Closing balance: " WS-CLOSING-BALANCE

              MOVE WS-CLOSING-BALANCE TO WS-CLOSING-BALANCE-OUT
              MOVE WS-CLOSING-BALANCE-OUT TO OUTPUT-FILE-CLOSING-BALANCE

              DISPLAY "-----------------"

              WRITE OUTPUT-FILE-RECORD

              END-PERFORM.

            CLOSE OUTPUT-FILE.
            CLOSE INPUT-FILE.

            STOP RUN.

      * ----------------------------------
      * | ANNUITY LOAN
      * ----------------------------------
       ANNUITY-LOAN.
           DISPLAY "YOU PICKED ANNUITY"

           PERFORM UNTIL WS-TERMS-DONE = INPUT-FILE-TERMS

      *       > ADD TERMS <
              ADD 1 TO WS-TERMS-DONE
              DISPLAY "Term: " WS-TERMS-DONE
              MOVE WS-TERMS-DONE TO OUTPUT-FILE-TERMS

      *       > OPENING BALANCE <
              IF WS-TERMS-DONE = 1
                 MOVE INPUT-FILE-PRINCIPAL TO WS-OPENING-BALANCE
                 END-IF
              IF WS-TERMS-DONE > 1
                 MOVE WS-CLOSING-BALANCE TO WS-OPENING-BALANCE
                 END-IF

              DISPLAY "Opening balance: " WS-OPENING-BALANCE
              MOVE WS-OPENING-BALANCE TO WS-OPENING-BALANCE-OUT
              MOVE WS-OPENING-BALANCE-OUT TO OUTPUT-FILE-OPENING-BALANCE

      *       > INTEREST PAYMENT <
              COMPUTE WS-INTEREST-PAYMENT = WS-OPENING-BALANCE / 100 *
                 INPUT-FILE-INTEREST
              DISPLAY "Interest payment: " WS-INTEREST-PAYMENT
              MOVE WS-INTEREST-PAYMENT TO WS-INTEREST-PAYMENT-OUT
              MOVE WS-INTEREST-PAYMENT-OUT TO
                 OUTPUT-FILE-INTEREST-PAYMENT

      *       > PRINCIPAL AND TOTAL PAYMENT <
              COMPUTE WS-TOTAL-PAYMENT =
              (INPUT-FILE-PRINCIPAL * (INPUT-FILE-INTEREST / 100)) /
              (1 - (1 / ((1 + (INPUT-FILE-INTEREST / 100)) **
                 INPUT-FILE-TERMS)))

               COMPUTE WS-PRINCIPAL-PAYMENT = WS-TOTAL-PAYMENT -
                 WS-INTEREST-PAYMENT

                 DISPLAY "Principal payment: " WS-PRINCIPAL-PAYMENT
                 MOVE WS-PRINCIPAL-PAYMENT TO
                    WS-PRINCIPAL-PAYMENT-OUT
                 MOVE WS-PRINCIPAL-PAYMENT-OUT TO
                    OUTPUT-FILE-PRINCIPAL-PAYMENT

                 DISPLAY "Total payment: " WS-TOTAL-PAYMENT
                 MOVE WS-TOTAL-PAYMENT TO WS-TOTAL-PAYMENT-OUT
                 MOVE WS-TOTAL-PAYMENT-OUT TO OUTPUT-FILE-TOTAL-PAYMENT

      *       > CLOSING BALANCE <
              IF WS-TERMS-DONE = 1
                 COMPUTE WS-CLOSING-BALANCE = INPUT-FILE-PRINCIPAL -
                    WS-PRINCIPAL-PAYMENT
                 END-IF
              IF WS-TERMS-DONE > 1
                 COMPUTE WS-CLOSING-BALANCE = WS-CLOSING-BALANCE -
                    WS-PRINCIPAL-PAYMENT
                 END-IF
              DISPLAY "Closing payment: " WS-CLOSING-BALANCE
              MOVE WS-CLOSING-BALANCE TO WS-CLOSING-BALANCE-OUT
              MOVE WS-CLOSING-BALANCE-OUT TO
                 OUTPUT-FILE-CLOSING-BALANCE

              DISPLAY "-----------------"

              WRITE OUTPUT-FILE-RECORD
           END-PERFORM

           CLOSE OUTPUT-FILE.
           CLOSE INPUT-FILE.

           STOP RUN.
