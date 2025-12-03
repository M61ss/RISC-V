# Scrivere un programma in RISC-V assembly che conti il numero di bit a 0 e a 1 contenuti nel registro
# x10. Il conteggio del numero di bit a 0 deve essere scritto in x11, quello dei bit a 1 in x12.

# Il numero in input è in x10
# Pongo in x10 0 e gli sommo 100 ===> x10 contiene 100
addi x10, x0, 100           # x10=100
addi x11, x0, 0             # x11=0     (numero di bit 0 incontrati)
addi x12, x0, 0             # x12=0     (numero di bit 1 incontrati)
addi x5, x0, 32             # x5=32     (dimensione di un int)

loop:
    beq x5, x0, end_loop
    andi x6, x10, 1
    beq x6, x0, zero_bit
    addi x12, x12, 1
    jal x0, next_bit        # l'indirizzo del punto d'origine lo metto in x0 perché non mi serve salvarlo

zero_bit:
    addi x11, x11, 1        # da qui prosegue direttamente a next_bit perché quella è una parte di codice da eseguire in ogni caso

next_bit:
    srli x10, x10, 1
    addi x5, x5, -1
    jal x0, loop

end_loop:
    ret