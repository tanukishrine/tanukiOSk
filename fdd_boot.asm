BITS 16
org 0x7c00

jmp start

; FAT headers stops at 3e
times 0x3e - ( $ - $$ ) db 0

bootdrive: db 0

; FLOPPY BOOT
; =============================================================
;  360KB 5.25" double density: 40 cylinders, 2 head,  9 sectors
;  1.2MB 5.25" high density:   80 cylinders, 2 head, 15 sectors
;  720KB 3.5"  double density: 80 cylinders, 2 head,  9 sectors
; 1.44MB 3.5"  high density:   80 cylinders, 2 head, 18 sectors
; =============================================================

; USB BOOT: 1024 cylinders, 16 head, 63 sectors

%define MAX_CYLINDER 80
%define MAX_HEAD 2
%define MAX_SECTOR 18

start:
	mov [bootdrive], dl	; store bootdrive for later
	cld			; clear direction flag

	; set up hardware stack
	xor ax, ax
	mov es, ax
	mov ds, ax
	mov ss, ax
	mov sp, ax

init_kernel:
	mov ch, 0		; cylinder
	mov cl, 2		; sector
	mov dh, 0		; head
	mov dl, [bootdrive]	; driver number

	mov bx, 0x0500		; destination address
	mov si, 16		; number of sectors to read

load_kernel:
	test si, si
	jz init_blocks
	dec si

	mov ah, 0x02		; read sector
	mov al, 1		; number of sectors to read
	int 0x13

	jc read_error

	add bx, 512		; destination of next sector

	; increment sector
	inc cl
	cmp cl, MAX_SECTOR
	jbe load_kernel

	; increment head
	mov cl, 1
	inc dh
	cmp dh, MAX_HEAD
	jb load_kernel

	; increment cylinder
	mov dh, 0
	inc ch
	cmp ch, MAX_CYLINDER
	jb load_kernel

	jmp $

init_blocks:
	mov bx, 0x7e00		; destination address
	mov si, 64		; number of sectors to read

load_blocks:
	test si, si
	jz done
	dec si

	mov ah, 0x02		; read sector
	mov al, 1		; number of sectors to read
	int 0x13

	jc read_error

	add bx, 512		; destination of next sector

	; increment sector
	inc cl
	cmp cl, MAX_SECTOR
	jbe load_blocks

	; increment head
	mov cl, 1
	inc dh
	cmp dh, MAX_HEAD
	jb load_blocks

	; increment cylinder
	mov dh, 0
	inc ch
	cmp ch, MAX_CYLINDER
	jb load_blocks

	jmp $

read_error:
	mov ah, 0x0e
	mov si, .msg
	mov cx, 14

.emit:	lodsb
	int 0x10
	loop .emit
	jmp $

.msg:	db "Error: INT13,2"

done:
	jmp 0:0x0500		; go to kernel

	; magic numbers
	times 510 - ( $ - $$ ) db 0
	db 0x55, 0xaa
