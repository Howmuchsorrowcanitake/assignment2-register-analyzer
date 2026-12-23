# assignment2-register-analyzer
# Assignment 2: Register and Memory Operations Analyzer

## A. Project Overview
This program shows how the CPU works with registers, memory, and flags. It implements register size experiments, several addressing modes, four processor flag experiments, and the AND, OR, XOR, and NOT operations. 

## B. Register Organization
General-purpose registers (RAX, RBX, RCX, RDX, RSI, RDI, R8-R15) hold data and addresses used in calculations. Smaller names refer to parts of the same register, not to separate storage.

| 64-bit | 32-bit (bits 0-31) | 16-bit (bits 0-15) | high 8 (bits 8-15) | low 8 (bits 0-7) |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

| Step | RAX |
|---|---|
| Load 0x123456789ABCDEF0 (EAX=9ABCDEF0, AX=DEF0, AH=DE, AL=F0) | 0x123456789ABCDEF0 |
| AL = 0x55 | 0x123456789ABCDE55 |
| AX = 0x1122 | 0x123456789ABC1122 |
| EAX = 0xAABBCCDD | 0x00000000AABBCCDD |

Writing to AL or AX keeps the other bits. Writing to EAX clears bits 32-63: this is a rule of the x86-64 architecture, which zero-extends every 32-bit result. It removes the dependency on the old value of the upper half.

| Register | Purpose | Type |
|---|---|---|
| RIP | Address of the next instruction | Special |
| RFLAGS | Status and control flags | Special |
| RSP | Top of the stack | Special (stack) |
| RBP | Base of the current stack frame | Can be general-purpose, usually a frame pointer |
| CS | Code segment | Segment |
| DS | Data segment | Segment |
| SS | Stack segment | Segment |
| ES | Extra segment | Segment |

In 64-bit mode the bases of CS, DS, SS and ES are treated as zero, and the program does not modify them.

RIP increases by the length of each executed instruction (instructions have different lengths); jumps, calls and returns load a new address. `push rax` decreases RSP by 8 and `pop rax` increases it by 8.

<img width="1907" height="570" alt="registers" src="https://github.com/user-attachments/assets/2aa594fa-68c6-4318-bd50-5ffb9b2194fd" />

<img width="1916" height="552" alt="special(2)" src="https://github.com/user-attachments/assets/7ceb496f-0b16-41a7-a0fb-c0ea2870d245" />


## C. Addressing Modes
| Mode | Example | Operand / effective address |
|---|---|---|
| Register | `mov rax, rbx` | value is in RBX |
| Immediate | `mov rcx, 100` | constant is inside the instruction |
| Direct | `mov rax, [numbers]` | address of `numbers` |
| Register indirect | `mov rax, [rbx]` | RBX |
| Based-indexed | `mov rax, [rbx + rcx*8]` | RBX + 3*8 (numbers[3]) |
| Displacement | `mov rax, [rbx + 8]` | RBX + 8 (numbers[1]) |
| Indexed + displacement | `mov rax, [rbx + rcx*8 + 8]` | RBX + 1*8 + 8 = RBX + 16 (numbers[2]) |
| Indexed + displacement | `mov rax, [rbx + rcx*8 + 16]` | RBX + 2*8 + 16 = RBX + 32 (numbers[4]) |

In each instruction the first operand is the destination and the second is the source. A register operand is read from a register; an immediate operand is a constant encoded in the instruction.

Effective address = base + index * scale + displacement. The base is the start of the array (RBX), the index selects an element (RCX), the scale is the element size (8 bytes for `dq`) and the displacement is a constant offset.

<img width="620" height="286" alt="memory" src="https://github.com/user-attachments/assets/cae09ed5-af0d-46a5-bc5c-47e86279b5ff" />


## D. Processor Flags
- **ZF** is 1 when the result is zero.
- **CF** is 1 on an unsigned carry or borrow.
- **SF** copies the most significant bit of the result.
- **OF** is 1 when a signed result does not fit in the destination.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

- 25 - 25 gives zero, so ZF is set.
- 3 is smaller than 5 as an unsigned number, so a borrow is needed (CF=1). The result 0xFFFE has bit 15 equal to 1 (SF=1). As a signed value it is -2, which fits, so OF=0.
- The signed 8-bit range is -128..127. 127 + 1 produces 0x80, which means -128 (OF=1, SF=1). As unsigned, 128 fits in 0..255, so CF=0.

Signed overflow (OF) concerns the signed interpretation; unsigned carry (CF) concerns the unsigned one.


## E. Bitwise Operations
| Operation | Operand A | Operand B | Result |
|---|---|---|---|
| AND | 0x3C (00111100) | 0x0F (00001111) | 0x0C (00001100) |
| OR | 0x3C (00111100) | 0x0F (00001111) | 0x3F (00111111) |
| XOR | 0x3C (00111100) | 0x0F (00001111) | 0x33 (00110011) |
| NOT | 0x3C (00111100) | - | 0xC3 (11000011) |

- **AND** gives 1 only if both bits are 1; bits 2 and 3 remain set.
- **OR** gives 1 if at least one bit is 1; bits 0-5 are set.
- **XOR** gives 1 if the bits differ; bits 0, 1, 4 and 5 differ.
- **NOT** inverts every bit of one operand. By design it does not affect any flags, while AND, OR and XOR clear CF and OF and set ZF and SF according to the result.

<img width="656" height="431" alt="bitwise" src="https://github.com/user-attachments/assets/1e5dbea6-e7b0-43e1-9140-1ec615ef967c" />


## F. Instructions to Compile and Run
1. Install SASM. In Settings > Build choose the NASM assembler and x64 mode.
2. Open `src/register_analyzer.asm`.
3. Build with Ctrl+F9, run with F9.
4. Set breakpoints, start debugging with F5, and enable Debug > Show registers and Show memory.

## G. Reflection
This assignment showed me that AL, AX, EAX and RAX are parts of one register, so changing a small part changes the large one, and writing to EAX also clears the upper half. Addressing modes are different ways to say where data is: in a register, in the instruction itself, or in memory at base + index * scale + displacement. Flags matter because they describe the result of an operation and let a program make decisions, and CF and OF show that unsigned and signed numbers have different limits.

Bitwise operations are used for masks (AND), setting bits such as permissions (OR), toggling bits and simple encryption (XOR) and inverting masks (NOT). One challenge was a build error in SASM, "undefined reference to WinMain", which was fixed by including io64.inc so that CMAIN is recognized as the entry point.
