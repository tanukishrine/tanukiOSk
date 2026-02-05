default: floppy.img run

floppy.img: fdd_boot.bin kernel.bin blocks.bin
	# 1.47MB (3.5") floppy
	dd if=/dev/zero of=$@ bs=512 count=2880
	dd if=fdd_boot.bin of=$@ bs=512 count=1 conv=notrunc
	dd if=kernel.bin of=$@ bs=512 seek=1 conv=notrunc
	dd if=blocks.bin of=$@ bs=512 seek=17 conv=notrunc

usb.img: usb_boot.bin kernel.bin
	dd if=/dev/zero of=$@ bs=512 count=720
	dd if=usb_boot.bin of=$@ bs=512 count=1 conv=notrunc
	dd if=kernel.bin of=$@ bs=512 seek=1 conv=notrunc
	dd if=blocks.bin of=$@ bs=512 seek=17 conv=notrunc

fdd_boot.bin: fdd_boot.asm
	nasm $< -o $@

usb_boot.bin: usb_boot.asm
	nasm $< -o $@

kernel.bin: kernel.asm
	nasm $< -o $@
	truncate -s $$((512 * 16)) $@

blocks.bin: blocks.fs blocks.py
	python3 blocks.py $< $@
	truncate -s $$((512 * 64)) $@

clean:
	rm *.bin
	rm *.img

run:
	qemu-system-i386 \
	-drive file=floppy.img,if=floppy,format=raw -boot a

usb: usb.img load
	sudo qemu-system-i386 \
	-drive file=/dev/disk4

load:
	diskutil unmountDisk /dev/disk4
	sudo dd if=usb.img of=/dev/rdisk4 bs=512 status=progress
	sync
	# diskutil eject /dev/disk4
