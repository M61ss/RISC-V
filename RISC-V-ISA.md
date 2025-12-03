# RISC-V ISA <!-- omit from toc -->

- [Operandi](#operandi)
- [Operazioni aritmetiche - somma e sottrazione](#operazioni-aritmetiche---somma-e-sottrazione)
  - [Operatori immediati o costanti](#operatori-immediati-o-costanti)
- [Words](#words)
- [Registri](#registri)
- [Interazione con la memoria](#interazione-con-la-memoria)
  - [Spostare dati](#spostare-dati)
- [Rappresentazione dei numeri](#rappresentazione-dei-numeri)
  - [Complemento a 2](#complemento-a-2)
  - [Estensione del segno](#estensione-del-segno)
- [Rappresentazione delle istruzioni](#rappresentazione-delle-istruzioni)
  - [Formato di tipo R (register)](#formato-di-tipo-r-register)
  - [Formato di tipo I (immediate)](#formato-di-tipo-i-immediate)
  - [Formato di tipo S (store)](#formato-di-tipo-s-store)
  - [Formato delle operazioni di shift](#formato-delle-operazioni-di-shift)
- [Operazioni matematiche](#operazioni-matematiche)
  - [`add` e `addi`](#add-e-addi)
  - [`sub`](#sub)
- [Load](#load)
  - [`lw`](#lw)
  - [`sw`](#sw)
- [Logical operations](#logical-operations)
  - [`slli`](#slli)
  - [`srli`](#srli)
  - [`and` e `andi`](#and-e-andi)
  - [`or` e `ori`](#or-e-ori)
  - [`xor` e `xori`](#xor-e-xori)
- [Jumps](#jumps)
  - [`beq`](#beq)
  - [`bne`](#bne)
  - [Creare un ciclo](#creare-un-ciclo)
  - [Altri jumps](#altri-jumps)
- [Procedure](#procedure)
  - [`jal`](#jal)
  - [`jalr`](#jalr)
- [Stringhe](#stringhe)
  - [`lbu`](#lbu)
  - [`sb`](#sb)
  - [`lhu`](#lhu)
  - [`sh`](#sh)
- [Stack](#stack)
- [Procedure annidate](#procedure-annidate)
- [Heap](#heap)

## Operandi

Il RISC-V contiene 32 registri per un rapido accesso ai dati. Per poter eseguire le operazioni, il RISC-V necessita che gli operandi si trovino nei registri. Il registro `x0` contiene sempre il valore `0`.

Il RISC-V può accedere alla memoria solo tramite istruzioni di trasferimento dati (dalla memoria ai registri o viceversa). Esso utilizza l'indirizzamento a byte e variabili a 32 o 64 bit, perciò due variabili in serie distano rispettivamente 4 o 8 byte in memoria.
\
Il RISC-V a 32 bit può gestire 2^32 byte di memoria, ovvero 2^30 parole della dimensione di 4 byte l'una.

## Operazioni aritmetiche - somma e sottrazione

```assembly
add x5, x6, x7
sub x5, x6, x7
```

Nel registro `x5` viene scritto il risultato del contenuto di `x6` sommandogli (`add`) o sottraendogli (`sub`) il contenuto di `x7`.

**Design principle**: _simplicity favours regularity_

### Operatori immediati o costanti

Spesso i programmi usano all'interno di un'operazione un costante per, ad esempio, incrementare l'indice di un array che si sta scorrendo.

Esiste nel RISC-V la possibilità di usare l'istruzione immediata `addi` (add immediate):

```assembly
addi x22, x22, 4
```

Nell'operazione di esempio riportata di sopra si aggiunge `4` al contenuto del registro `x22`. Lavorando a 32 bit questa operazione corrisponde al passaggio alla parola successiva.

**Design principle**: _make the common case fast_

> [!IMPORTANT] Migliorare le performance
>
> Usare le istruzioni immediate permette di ridurre le operazioni da eseguire e richiede meno energia perché non è necessario mantenere la costante in memoria.

> [!IMPORTANT] Negare il contenuto di un registro
>
> Si può negare il contenuto di un registro usando `sub` con il contenuto del registro `x0` (che è sempre `0`) come primo operando.

## Words

Chiameremo "**word**" una parola a 32 bit, "**double word**" una parola a 64 bit.

## Registri

I nomi dei registri del RISC-V sono composti da una `x` seguita da un numero da 0 a 31.

Elenco dei registri e il rispettivo contenuto:

- `x0`: valore costante 0.
- `x1`: return address.
- `x2`: stack pointer.
- `x3`: global pointer.
- `x4`: thread pointer.
- `x5-x7`, `x28-x31`: temporaries.
- `x8`: frame pointer.
- `x9`, `x18-x27`: saved registers.
- `x10`, `x11`: function arguments/results.
- `x12-x17`: function arguments.

> [!IMPORTANT] Numero di registri
> Un basso numero di registri corrisponde a una maggiore velocità del ciclo di clock.

**Design principle**: _smaller is better_

## Interazione con la memoria

Come abbiamo detto, per eseguire operazioni aritmetiche il RISC-V richiede che i dati siano sui registri. Per questa ragione esistono le istruzioni di trasferimento dati.

La memoria viene vista dal RISC-V come un grande vettore monodimensionale. Ad essa è possibile accedervi utilizzando un indirizzo che stabilisce in quale cella recuperare il dato.
\
**La numerazione degli indirizzi parte da 0.**

Nel RISC-V la memoria è **byte-addressed**, ovvero ogni indirizzo identifica un byte. Ciò significa che sommare 1 a un indirizzo vuol dire passare al byte di memoria successivo a quello considerato.

Il RISC-V è **little endian**, quindi il byte meno significativo di una parola si trova all'indirizzo più piccolo.

Per accedere a una parola in memoria, l'istruzione deve fornire l'indirizzo di memoria corrispondente al byte in cui essa ha inizio.

### Spostare dati

L'istruzione che sposta un dato dalla memoria a un registro si chiama "**load**".
Nel RISC-V si chiama `lw` (load word) e la sua sintassi è la seguente:

```assembly
lw x5, 40(x6)
```

`lw` salva nel registro `x5` il dato che recuperiamo dalla memoria all'indirizzo `x6` + `40`.
\
L'indirizzo del dato in memoria viene ottenuto dalla costante, detta "**offset**", sommata al contenuto del registro con cui essa è in coppia, detto "**registro base**".

L'istruzione opposta è detta "**store**". Trasferisce il contenuto di un registro in memoria. Nel RISC-V si chiama `sw` (store word) e ha la sintassi:

```assembly
sw x5, 40(x6)
```

`sw` scrive in memoria all'indirizzo `x6` + `40` il valore contenuto nel registro `x5`.

> [!TIP]
>
> Lavorare con la memoria significa eseguire tante operazioni di load/store. Per questo motivo i compilatori cercano di usare i registri il più possibile.

## Rappresentazione dei numeri

In uno spazio di rappresentazione a 32 bit si compongono numeri positivi da 0 a 2^31-1, riservando quindi il bit più significativo alla rappresentazione del segno: i numeri negativi hanno il bit più significativo pari a 1.
\
In questo modo si ottiene un range di valori che, più in generale, si estende da -2^(n-1) a 2^(n-1) - 1.

> [!WARNING]
>
> 2^(n-1) non ha il suo corrispondente positivo. La ragione sta nel fatto che nel conteggio dei numeri positivi si include anche lo 0.

### Complemento a 2

Per effettuare correttamente le operazioni aritmetiche è necessario rappresentare i numeri negativi in complemento a 2 (si ricorda che il calcolatore è in grado di fare soltanto le somme).

Per eseguire il complemento a 2 bisogna:

- Invertire tutti i bit del numero positivo, trasformando gli 1 in 0 e viceversa.
- Sommare 1 al numero risultante.

### Estensione del segno

Nel caso in cui desideri rappresentare un numero inizialmente codificato a n bit in una codifica con più bit devo replicare il bit di segno a sinistra.

_Esempio_:

In 8 bit:

+2 = **0**000 0010
\
-2 = **1**111 1110

Diventa in 16 bit:

+2 = **0000 0000 0**000 0010
\
-2 = **1111 1111 1**111 1110

## Rappresentazione delle istruzioni

Tutte le istruzioni del RISC-V sono codificate come parole a 32 bit aventi uno specifico formato.

### Formato di tipo R (register)

Questo formato viene usato per le istruzioni di registro.

![instruction_sample_r](resources\instruction_sample_r.png)

Campi dell'istruzione:

- opcode (operative code): definisce l'operazione base dell'istruzione.
- rd (destination registry): registro di destinazione del risultato.
- funz3: codice operativo aggiuntivo a 3 bit.
- rs1 (source register 1): registro sorgente per il primo operando.
- rs2 (source register 2).
- funz7: codice operativo aggiuntivo di 7 bit.

### Formato di tipo I (immediate)

Questo formato viene usato per le operazioni immediate o richiedenti costanti.

![instruction_sample_i](resources\instruction_sample_i.png)

Campi dell'istruzione:

- opcode (operative code): definisce l'operazione base dell'istruzione.
- rd (destination registry): registro di destinazione del risultato.
- funct3: codice operativo aggiuntivo a 3 bit.
- rs1 (source register 1): registro sorgente per il primo operando.
- immediate: operando costante oppure offset da aggiungere all'indirizzo di base.

### Formato di tipo S (store)

Questo formato viene usato per le operazioni di salvataggio in memoria.

![instruction_sample_s](resources\instruction_sample_s.png)

- opcode (operative code): definisce l'operazione base dell'istruzione.
- funct3: codice operativo aggiuntivo a 3 bit.
- rs1 (source register 1): registro che contiene l'indirizzo di memoria di base.
- rs2 (source register 2): registro che contiene l'operando che deve essere salvato in memoria.
- immediate: operando costante oppure offset da aggiungere all'indirizzo di base, composto dai due blocchi bianchi (7+5 bit).

### Formato delle operazioni di shift

Questo formato viene usato per le operazioni di shift dei bit.

![instruction_sample_shift](resources\instruction_sample_shift.png)

- opcode (operative code): definisce l'operazione base dell'istruzione.
- rd (destination registry): registro di destinazione del risultato.
- funct3: codice operativo aggiuntivo a 3 bit.
- rs1 (source register 1): registro che contiene l'indirizzo di memoria di base.
- immed: definisce di quante posizioni deve essere eseguito lo shift.
- funct6: codice operativo aggiuntivo di 6 bit.

## Operazioni matematiche

### `add` e `addi`

Sintassi:

```asm
add rd, rs1, rs2
addi rd, rs1, n
```

Vale a dire:

- `add`: `rd = rs1 + rs2`.
- `addi`: `rd = rs1 + n`, dove `n` è un numero intero.

### `sub`

Sintassi:

```asm
sub rd, rs1, rs2
```

Vale a dire: `rd = rs1 - rs2`.

## Load

### `lw`

"Load word".
\
Sintassi:

```asm
lw rd, n(rs1)
```

Salva nel registro `rd` la parola salvata in memoria all'indirizzo `rs1 + n`, dove `n` è un numero intero.

Esistono altre 2 operazioni di load, aventi medesima sintassi, che caricano dalla memoria rispettivamente mezza parola o un byte: `lh` ("load half word") e `lb` ("load byte").

In aggiunta, per lavorare con parole senza segno, esistono le varianti `lwu`, `lhu` e `lbu`, dove `u` sta per "unsigned".

### `sw`

"Store word".
\
Sintassi:

```asm
sw rs1, n(rs2)
```

Scrive in memoria all'indirizzo `rs2 + n` la parola contenuta nel registro `rs1`.

## Logical operations

### `slli`

"Slide left logical immediate".
\
Sintassi:

```asm
slli
```

### `srli`

"Slide right logical immediate".
\
Sintassi:

```asm
srli
```

### `and` e `andi`

Sintassi:

```asm
and rd, rs1, rs2
andi rd, rs1, n
```

Vale a dire:

- `and`: `rd = rs1 & rs2`.
- `andi`: `rd = rs1 & n`, dove `n` è un numero intero.

### `or` e `ori`

Sintassi:

```asm
or rd, rs1, rs2
ori rd, rs1, n
```

Vale a dire:

- `or`: `rd = rs1 | rs2`.
- `ori`: `rd = rs1 | n`, dove `n` è un numero intero.

### `xor` e `xori`

Sintassi:

```asm
xor rd, rs1, rs2
xori rd, rs1, n
```

Vale a dire:

- `xor`: `rd = rs1 ^ rs2`.
- `xori`: `rd = rs1 ^ n`, dove `n` è un numero intero.

Le operazioni di exclusive or sono comprensive delle operazioni di not: infatti, ponendo `rs1` in xor con un numero composto da soli bit a 1, si ottiene esattamente la negazione di `rs1`.

## Jumps

### `beq`

"Branch if equal".
\
Sintassi:

```asm
beq rs1, rs2, L1
```

Va all'istruzione etichettata con `L1` se il contenuto del registro `rs1` è uguale a quello del registro `rs1`.

> [!NOTE] L1
>
> `L1` è un'etichetta (label). Tutte le istruzioni possono essere identificate da un'etichetta, che, dal punto di vista della macchina, corrisponde all'indirizzo dell'istruzione, che, per semplicità, viene nominata con un'etichetta human-readable.
>
> ```asm
> beq rs1, rs2, L1
> add rs3, rs4, rs5
> L1:
> ```
>
> L'istruzione `add` viene eseguita solo se i contenuti di `rs1` e `rs2` sono diversi.
> \
> Ricordare che è possibile effettuare dei jump verso etichette che sono precedenti all'istruzione di jump.

### `bne`

"Branch if not equal".
\
Sintassi:

```asm
beq rs1, rs2, L1
```

Va all'istruzione etichettata con `L1` se il contenuto del registro `rs1` è diverso da quello del registro `rs1`.

### Creare un ciclo

```asm
Ciclo: slli x10, x22, 2   # x10 = i * 4
add x10, x10, x25         # X10 = indirizzo di salva[i]
lw x9, 0(x10)             # x9 = salva[i]
bne x9, x24, Esci         # vai a Esci se salva[i] != k
addi x22, x22, 1          # i = i + 1
beq x0, x0, Ciclo         # torna a Ciclo
Esci:
```

### Altri jumps

La sintassi è la medesima vista per i precedenti:

- `blt`: branch if less than;
- `bge`: branch if greather or equal;
- `bltu`: branch if less than unsigned;
- `bgeu`: branch if greather than or equal unsigned.

> [!IMPORTANT] Complemento a 2
>
> Per `blt` e `bge` si presuppone che i numeri siano espressi in complemento a 2, dunque con segno. Per lavorare con i numeri senza segno bisogna utilizzare `bltu` o `bgeu`.

## Procedure

Per eseguire una procedura è necessario:

- Mettere i parametri in un luogo accessibile alla procedura;
- Trasferire il controllo alla procedura;
- Acquisire le risorse necessarie all'esecuzione della procedura ed eseguirla;
- Mettere il risultato in un luogo accessibile al chiamante;
- Restituire il controllo al punto d'origine.

Si ricordano i registri usati dal RISC-V per implementare le procedure:

- Registri dal `x10` al `x17`: contengono i parametri da passare alla procedura e i risultati che essa restituisce;
- Registro `x1`: contiene l'indirizzo per tornare al punto d'origine. In `x1` quindi viene salvato il valore PC + 4, ovvero l'indirizzo della prossima istruzione del punto d'origine.

### `jal`

"Jump and link".
\
Sintassi:

```asm
jal x1, indirizzoProcedura
```

Questo comando si utilizza per fare un jump verso `indirizzoProcedura`. L'istruzione `jal` salva nel registro `x1` il punto d'origine.

### `jalr`

"Jump and link register".
\
Sintassi:

```asm
jalr x0, 0(x1)
```

Si utilizza per tornare da una procedura al punto d'origine, nonché il suo chiamante. Salta all'indirizzo memorizzato in `x1`. `x0` viene usato per questioni architetturali ed è intercambiabile con `0`.

## Stringhe

Le stringhe sono vettori di caratteri. Si usa il primo elemento del vettore per stabilire la lunghezza della stringa, che dovrà quindi essere salvato in un registro di appoggio, e viene utilizzato un carattere particolare per denotare il raggiungimento del termine della stringa (in C si usa lo 0).

### `lbu`

"Load byte unsigned"
\
Sintassi:

```asm
lbu x12, 0(x10)
```

Carica un byte dalla memoria all'indirizzo `0(x10)` nel registro `x12`.

### `sb`

"Store byte".
\
Sintassi:

```asm
sb x12, 0(x10)
```

Il byte meno significativo contenuto in `x12` viene salvato in memoria all'indirizzo `0(x10)`.

### `lhu`

"Load half unsigned".
\
Sintassi:

```asm
lhu x19, 0(x10)
```

Carico dall'indirizzo di memoria `0(x10)` un dato e lo salvo nel registro `x12`.
\
In questo modo è possibile gestire le stringhe codificate in UNICODE, che hanno caratteri di dimensione di 2 byte l'uno (half word).

### `sh`

"Store half".
\
Sintassi:

```asm
sh x19, 0(x10)
```

Salvo in memoria all'indirizzo `0(x10)` il dato contenuto nel registro `x19`.

## Stack

Se un compilatore durante una procedura ha bisogno di più registri degli otto messi a disposizione per il passaggio dei parametri, deve ripristinare il contenuto precedente dei registri utilizzati.
\
Per fare ciò si utilizza lo stack, che è una coda di tipo LIFO. Lo stack risiede in memoria, quindi esso viene implementato su di essa. Esso si costruisce per **indirizzi decrescenti**.

Tutte le volte che aggiungo o tolgo un elemento dallo stack, esso va aggiornato manualmente in assembly.
\
Nel RISC-V lo stack pointer si trova nel registro `x2` e viene incrementato o decrementato rispettivamente quando si inserisce o rimuove una parola da esso.

_Esempio_:

```asm
addi sp, sp, -12  # faccio posto per tre elementi nello stack
sw x5, 8(sp)
sw x6, 4(sp)
sw x20, 0(sp)
add x5, x10, x11  # eseguo le due somme e la sottrazione
add x6, x12, x13
sub x20, x5, x6
add x10, x20, 0   # scrivo f in un registro dei parametri per restituirlo
lw x20, 0(sp)     # rimetto a posto i registri x20, x6 e x5
lw x6, 4(sp)
lw x5, 8(sp)
addi sp, sp, 12   # elimino tre elementi dallo stack
jalr x0, 0(x1)    # ritorno al programma chiamante
```

## Procedure annidate

A volte le procedure possono chiamare altre procedure o invocare "cloni" di loro stesse.

Per evitare conflitti:

- Il programma chiamante salva nello stack qualunque registro argomento o temporaneo;
- Il programma chiamato salverà sullo stack il registro di ritorno `x1` e i registri da preservare `x5-x7`, `x18-x27` di cui ha bisogno.

Terminata la procedura annidata, il contenuto dei registri verrà ripristinato con quello dello stack.

_Esempio_:

Esempio di procedura ricorsiva che calcola il fattoriale di un numero:

```asm
addi sp, sp, -8         # faccio posto per due elementi sullo stack
sw x1, 4(sp)            # salvo l’indirizzo di ritorno
sw x10, 0(sp)           # salvo x10
addi x5, x10, -1        # x5 = n-1
bge x5, x0, L1          # se (n-1) >=0, vai a L1
addi x10, x0, 1         # restituisci 1
addi sp, sp, 8          # rimuovi dallo stack
jalr x0, 0(x1)          # ritorna al chiamante

L1:
  addi x10, x10, -1     # n >= 1: l’argomento diventa n-1
  jal x1, fatt          # chiamata a fatt con (n-1)
  addi x6, x10, 0       # sposta il risultato di fatt(n-1) in x6
  lw x10, 0(sp)         # ripristina l’argomento, n
  lw x1, 4(sp)          # ripristina il registro di ritorno
  addi sp, sp, 8        # elimina 2 elementi dallo stack
  mul x10, x10, x6      # restituisci n * fatt(n-1)
  jalr x0, 0(x1)        # ritorna al chiamante
```

## Heap

Nell'heap vengono posti i dati dinamici.
\
Esso si costruisce per **indirizzi crescenti**, quindi se stack e heap crescono oltre il limite, arriveranno a collidere, provocando l'errore stack overflow.
