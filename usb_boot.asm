BITS 16
org 0x7c00

jmp start

; FAT headers stops at 3e
times 0x3e - ( $ - $$ ) db 0

bootdrive: db 0

; USB BOOT
%define MAX_CYLINDER 1024
%define MAX_HEAD 16
%define MAX_SECTOR 63

start:
	mov [bootdrive], dl	; store bootdrive for later

	cld			; clear direction flag

	; set up hardware stack
	xor ax, ax
	mov es, ax
	mov ss, ax
	mov ds, ax
	mov sp, ax

	; load kernel
	mov	ah, 0x02
	mov	al, 59		; sector count
	mov	ch, 0		; cylinder
	mov	cl, 2		; sector
	mov	dh, 0		; head
	mov	dl, [bootdrive]
	mov	bx, 0x0500	; destination address
	int	0x13

	; load source
	mov	ah, 0x02
	mov	al, 3		; sector count
	mov	ch, 0		; cylinder
	mov	cl, 61		; sector
	mov	dh, 0		; head
	mov	dl, [bootdrive]
	mov	bx, 0x7e00	; destination address
	int	0x13

	mov	ah, 0x02
	mov	al, 60		; sector count
	mov	ch, 0		; cylinder
	mov	cl, 1		; sector
	mov	dh, 1		; head
	mov	dl, [bootdrive]
	add	bx, 512*3	; destination address
	int	0x13

	jmp 0:0x0500		; go to kernel

read_error:
	mov ah, 0x0e
	mov si, .msg
	mov cx, 14

.emit:	lodsb
	int 0x10
	loop .emit
	jmp $

.msg:	db "Error: INT13,2"

	; magic numbers
	times 510 - ( $ - $$ ) db 0
	db 0x55, 0xaa
