import sys

# ISA Opcode & Funct Mapping (12-bit Custom NPU)
OPCODE_MAP = {
    "ADD":  "0000",
    "SUB":  "0001",
    "LW":   "0010",
    "SW":   "0011",
    "BNEZ": "0100",  # BEQZ를 BNEZ로 이름 변경 및 유지
    "ADDI": "0101",
    "SRAI": "0110",
    "LIM":  "0111",
    "MAT":  "1000",
    "HALT": "1111"
}

MAT_FUNCT_MAP = {
    "MADD":   "000",
    "MSUB":   "001",
    "MMULSW": "010",
    "MLWX1":  "101",
    "MLWX2":  "100",
    "MSWX1":  "110",
    "MSWX2":  "111"
}

def parse_reg(reg_str):
    reg_str = reg_str.strip().lower()
    if not reg_str.startswith('x'):
        raise ValueError(f"Invalid register format: {reg_str}")
    reg_num = int(reg_str[1:])
    if not (0 <= reg_num <= 15):
        raise ValueError(f"Register out of bounds (x0~x10 valid): {reg_str}")
    return f"{reg_num:04b}"

def parse_num(val_str, bits=12):
    val_str = val_str.strip()
    base = 16 if val_str.lower().startswith(('0x', '-0x')) else (2 if val_str.lower().startswith(('0b', '-0b')) else 10)
    val = int(val_str, base)
    
    min_val = -(1 << (bits - 1))
    max_val = (1 << bits) - 1
    if not (min_val <= val <= max_val):
        raise ValueError(f"Value {val_str} out of bounds for {bits}-bit width.")
        
    mask = (1 << bits) - 1
    return f"{val & mask:0{bits}b}"

def assemble_instruction(parts):
    inst = parts[0].upper()

    if inst == "HALT":
        return OPCODE_MAP["HALT"] + "00000000"

    # BEQZ가 있던 자리를 BNEZ로 교체
    elif inst in ["ADD", "SUB", "LW", "SW", "BNEZ"]:
        if len(parts) != 3:
            raise ValueError(f"{inst} requires 2 operands (Rd, Rs)")
        return OPCODE_MAP[inst] + parse_reg(parts[1]) + parse_reg(parts[2])

    elif inst in ["ADDI", "SRAI"]:
        if len(parts) != 3:
            raise ValueError(f"{inst} requires 2 operands (Rd, Imm4)")
        return OPCODE_MAP[inst] + parse_reg(parts[1]) + parse_num(parts[2], 4)

    elif inst == "LIM":
        if len(parts) != 2:
            raise ValueError("LIM requires 1 operand (Imm8)")
        return OPCODE_MAP["LIM"] + parse_num(parts[1], 8)

    elif inst in MAT_FUNCT_MAP:
        opcode = OPCODE_MAP["MAT"]
        funct = MAT_FUNCT_MAP[inst]
        
        if inst in ["MADD", "MSUB"]:
            return opcode + "0" + funct + "0000"
        else:
            reg_bits = parse_reg(parts[1]) if len(parts) >= 2 else "1010"
            return opcode + "0" + funct + reg_bits

    else:
        raise ValueError(f"Unknown instruction: {inst}")

def main():
    if len(sys.argv) != 3:
        print("Usage: python assembler.py <input.s> <output.hex>")
        sys.exit(1)

    in_file, out_file = sys.argv[1], sys.argv[2]
    memory = ["000"] * 1024 
    
    curr_addr = 0 
    mode = "TEXT" 

    with open(in_file, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    for line_num, raw_line in enumerate(lines, 1):
        line = raw_line.split('//')[0].split('#')[0].strip()
        if not line:
            continue

        tokens = line.replace(',', ' ').split()
        directive = tokens[0].upper()

        try:
            if directive == ".TEXT":
                mode = "TEXT"
                continue
            elif directive == ".DATA":
                mode = "DATA"
                continue
            elif directive in [".ORG", "ORG"]:
                if len(tokens) != 2:
                    raise ValueError(".ORG requires an address (e.g., .ORG 0x100)")
                curr_addr = int(tokens[1], 0)
                if not (0 <= curr_addr < 1024):
                    raise ValueError(f"Address {hex(curr_addr)} out of SRAM range (0x000~0x3FF)")
                continue

            if mode == "TEXT":
                bin_str = assemble_instruction(tokens)
                memory[curr_addr] = f"{int(bin_str, 2):03x}"
                curr_addr += 1
            elif mode == "DATA":
                for val_token in tokens:
                    bin_str = parse_num(val_token, 12)
                    memory[curr_addr] = f"{int(bin_str, 2):03x}"
                    curr_addr += 1

        except Exception as e:
            print(f"[Syntax Error] Line {line_num} ('{raw_line.strip()}'): {e}")
            sys.exit(1)

    with open(out_file, 'w', encoding='utf-8') as f:
        for word in memory:
            f.write(f"{word}\n")
            
    print(f"Build Success: '{in_file}' -> '{out_file}'")

if __name__ == '__main__':
    main()