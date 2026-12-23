/* Controller v1.09: relay the calculated battery in outgoing RF bytes 5/6,
 * not in the shared scanner word. The stock builder returns a 20-byte packet
 * in r0; wrap that call, preserving r4/LR, then repair sum8 and sum16.
 * Fixed TC32 instruction encodings are intentional: these are the exact
 * hardware-tested bytes, not ARM Thumb. The build check compares the full
 * unbranded image against the tested SHA-256. Addresses are image addresses.
 * Keep the scanner, receiver relay and host decoder unchanged.
 */
.section .tramp, "ax"
	/* 0xa350: call shim at 0x18280 */
	.byte 0x0d, 0x90, 0x96, 0x9f

.section .shim, "ax"
shim:
	.byte 0x10, 0x65	/* push {r4,lr} */
	.byte 0xe8, 0x97, 0x0d, 0x9d	/* call original RF builder (0x0ca0) */
	.byte 0x0d, 0x09	/* ldr r1,[pc,#52] -> 0x182bc */
	.byte 0x09, 0x48	/* ldrb r1,[r1] */
	.byte 0x1f, 0xa2	/* mov r2,#31 */
	.byte 0x0a, 0x00	/* and r2,r1 */
	.byte 0xd2, 0xf0	/* lsl r2,r2,#3 */
	.byte 0x43, 0x49	/* ldrb r3,[r0,#5] */
	.byte 0x07, 0xa4	/* mov r4,#7 */
	.byte 0x23, 0x00	/* and r3,r4 */
	.byte 0x13, 0x03	/* orr r3,r2 */
	.byte 0x43, 0x41	/* strb r3,[r0,#5] */
	.byte 0x60, 0xa2	/* mov r2,#0x60 */
	.byte 0x11, 0x00	/* and r1,r2 */
	.byte 0x83, 0x49	/* ldrb r3,[r0,#6] */
	.byte 0x13, 0x02	/* bic r3,r2 */
	.byte 0x0b, 0x03	/* orr r3,r1 */
	.byte 0x83, 0x41	/* strb r3,[r0,#6] */
	.byte 0x00, 0xa2	/* mov r2,#0 */
	.byte 0x00, 0xa3	/* mov r3,#0 */
	.byte 0xc1, 0x1c	/* loop: ldrb r1,[r0,r3] */
	.byte 0x52, 0xe8	/* add r2,r2,r1 */
	.byte 0x01, 0xb3	/* add r3,#1 */
	.byte 0x11, 0xab	/* cmp r3,#17 */
	.byte 0xfa, 0xc1	/* bne loop */
	.byte 0x42, 0x44	/* strb r2,[r0,#17] */
	.byte 0x42, 0x22	/* strh r2,[r0,#18] */
	.byte 0x10, 0x6d	/* pop {r4,pc} */
	.byte 0x00, 0x00	/* unreachable alignment padding */
	.word battery
