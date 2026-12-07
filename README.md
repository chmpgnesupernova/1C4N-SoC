# 1C4N-SoC

## 1. System Overview

1 Host CPU, 4 NPUs. Real-Time CNN Inference SoC.

The board uses five identical 12-bit CPU chips with a 2×2 matrix extension: one Host and four Workers (NPUs). The Host boots from Boot ROM, controls the peripherals and hands out work. The Worker Cluster runs the convolution in parallel, and the Host combines the partial results into the final classification. Camera frames move by Video DMA into Shared RAM. The application program lives in Flash and can be replaced without changing the hardware.

Only the CPU chip is synthesized and placed and routed. The controllers are synthesizable RTL. The memories are behavioral models.

## 2. Source

```
chip/       CPU chip (synthesis and P&R target)
  top/      top_pkg (ISA enums), top_if (CPU-memory interface)
  rtl/      CORE, CPU_CONTROL, REGFILE (16 regs), ALU_CORE, ADDER, MUL
  pnrSrc/   padded top (irq input, bus OE = memwrite)
  tb/       chip-level directed tests (20 instructions, interrupt)

board/      system RTL
  pkg/      soc_pkg (memory map, registers, vectors), soc_if (bus interfaces)
  host/     host_block: Host CPU, Host SRAM, Boot ROM, local decoder, Interrupt Controller
  bus/      sys_bus_ctrl (decode, BOOT_CTRL, Flash regs), shared_arb (Host first, DMA/CC round-robin)
  periph/   intc, video_dma, cluster_ctrl, gpio
  worker/   worker_node: Worker CPU, Local SRAM, port mux by rst_n
  mem/      sram_async, flash, boot_rom (behavioral)
  soc_top   board top

sw/         firmware and tools (see 3)

verif/      verification (UVM + Verilator)
  cpu/      random instructions vs ISS
  uvm/      agents (camera, GPIO, bus monitor), env (scoreboard, reference model, coverage), sequences, tests
  sva/      concurrent assertions, bound to RTL
  sim/      Makefile, file lists
```

## 3. Software

```
sw/
  map/      soc_map.yaml (single source of the memory map) → soc_pkg.sv, soc_map.inc
  tools/    asm.py (assembler: labels, .EQU, .INCLUDE, register aliases)
            iss.py (instruction set simulator, interrupt and peripheral models)
            mkflash.py (packs firmware and user data into flash.hex)
  boot/     bootloader: POST, copies Host Firmware and User Data, starts Host Firmware
  host/     Host Firmware: init, interrupt handlers, frame queue, cluster control, FC, GPIO output
  worker/   Worker Firmware: tile convolution, writes DONE
  app/      CNN application: digit recognition on 32×32 binary images
            (training, quantization, weight images, golden model)
  tests/    Flash images for error scenarios
```
