# Scrivere un programma in RISC-V assembly che trovi il massimo di un array di interi a 32 bit (in
# complemento a due). L’indirizzo di base del vettore è in x10, la sua lunghezza in x11.

# [5, 4, 7] 0x120 base address
addi x10, x0, 0x120
addi x11, x0, 3     # lenght
addi x12, x0, 5
sw x12, 0(x10)
addi x12, x0, 4
sw x12, 4(x10)
addi x12, x0, 7
sw x12, 8(x10)

lw x5, 0(x10)       # registro che conterrà il massimo, inizializzato a array[0]

loop:
    beq x11, x0, end_loop
    lw x6, 0(x10)
    bge x5, x6, no_change
    add x5, x6, x0      # max = array[i]    metodo per sostituire un dato in un registro con un altro

no_change:
    addi x11, x11, -1
    addi x10, x10, 4
    jal x0, loop

end_loop:
    ret