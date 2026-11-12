import math

DEPTH = 16384         # Number of entries (14-bit address)
WIDTH = 16            # 16-bit signed output
MAX_VAL = (2**(WIDTH - 1)) - 1  # 0x7FFF for 16-bit signed

with open(f"sine_lut_{WIDTH}bit.hex", "w") as f:
    for i in range(DEPTH):
        angle = (2.0 * math.pi * i) / DEPTH
        val = int(round(math.sin(angle) * MAX_VAL))
        # Format as 4-character uppercase hex (two's complement)
        hex_val = f"{val & 0xFFFF:04X}"
        f.write(hex_val + "\n")

print(f"Sine lookup table generated: sine_lut_{WIDTH}bit.hex with {DEPTH} entries.")
