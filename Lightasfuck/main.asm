format ELF64 executable 3       ; Indique à FASM de créer directement le binaire Linux
segment readable executable

entry start

start:
    mov r12, 0          ; R12 sera notre compteur (0 à 10000)

.boucle:
    ; --- Conversion du nombre en texte (Stack) ---
    mov rax, r12
    mov rcx, 10
    mov rbx, rsp        ; On utilise la pile pour stocker les caractères
    dec rbx
    mov byte [rbx], 10  ; Ajoute un retour à la ligne (\n)
    
.convert_loop:
    xor rdx, rdx
    div rcx             ; Divise RAX par 10 (le reste est dans RDX)
    add dl, '0'         ; Convertit le chiffre en caractère ASCII
    dec rbx
    mov [rbx], dl       ; Stocke le caractère sur la pile
    test rax, rax
    jnz .convert_loop

    ; --- Affichage dans la console (Syscall Write) ---
    mov rax, 1          ; syscall 1 = write
    mov rdi, 1          ; fd 1 = stdout
    mov rsi, rbx        ; Adresse du début de la chaîne
    mov rdx, rsp
    sub rdx, rbx        ; Calcule la longueur de la chaîne
    syscall

    ; --- Incrémentation et condition d'arrêt ---
    inc r12
    cmp r12, 10000
    jle .boucle

    ; --- Sortie propre (Syscall Exit) ---
    mov rax, 60         ; syscall 60 = exit
    xor rdi, rdi        ; code de sortie 0
    syscall