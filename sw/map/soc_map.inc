// 자동 생성 파일. 직접 고치지 말고 sw/map/soc_map.yaml 을 고친 뒤 gen_map.py 를 실행한다.
.EQU WORD_BITS                0x00C  // param
.EQU ADDR_BITS                0x00A  // param
.EQU PC_BITS                  0x009  // param
.EQU RESET_VECTOR             0x000  // param
.EQU IRQ_VECTOR               0x004  // param
.EQU FLASH_WORDS              0x1000  // param
.EQU FRAME_WORDS              0x080  // param
.EQU CC_TIMEOUT               0x10000  // param
.EQU WORKERS                  0x004  // param
.EQU GATHER_WORDS             0x010  // param
.EQU HOST_SRAM_BASE           0x000  // host
.EQU HOST_SRAM_SIZE           0x200  // host
.EQU SHARED_BASE              0x200  // host
.EQU SHARED_SIZE              0x1C0  // host
.EQU MMIO_BASE                0x3C0  // host
.EQU MMIO_SIZE                0x040  // host
.EQU STACK_BASE               0x200  // shared
.EQU STACK_SIZE               0x060  // shared
.EQU USER_DATA_BASE           0x260  // shared
.EQU USER_DATA_SIZE           0x080  // shared
.EQU SYS_VARS_BASE            0x2E0  // shared
.EQU SYS_VARS_SIZE            0x010  // shared
.EQU SYS_QUEUE_BASE           0x2F0  // shared
.EQU SYS_QUEUE_SIZE           0x010  // shared
.EQU FRAME_SLOT_BASE          0x300  // shared
.EQU FRAME_SLOT_SIZE          0x080  // shared
.EQU PARTIAL_BASE             0x380  // shared
.EQU PARTIAL_SIZE             0x040  // shared
.EQU W_CODE_BASE              0x000  // worker
.EQU W_CODE_SIZE              0x200  // worker
.EQU W_WEIGHT_BASE            0x200  // worker
.EQU W_WEIGHT_SIZE            0x100  // worker
.EQU W_INPUT_BASE             0x300  // worker
.EQU W_INPUT_SIZE             0x080  // worker
.EQU W_OUTPUT_BASE            0x380  // worker
.EQU W_OUTPUT_SIZE            0x070  // worker
.EQU W_ARGS_BASE              0x3F0  // worker
.EQU W_ARGS_SIZE              0x00F  // worker
.EQU W_DONE_BASE              0x3FF  // worker
.EQU W_DONE_SIZE              0x001  // worker
.EQU FL_HOST_FW_BASE          0x000  // flash
.EQU FL_HOST_FW_SIZE          0x200  // flash
.EQU FL_USER_DATA_BASE        0x200  // flash
.EQU FL_USER_DATA_SIZE        0x200  // flash
.EQU FL_WORKER_FW_BASE        0x400  // flash
.EQU FL_WORKER_FW_SIZE        0x400  // flash
.EQU FL_SPARE_BASE            0x800  // flash
.EQU FL_SPARE_SIZE            0x800  // flash
.EQU W_ARG_TILE_ID            0x3F0  // worker arg
.EQU W_ARG_FRAME_ID           0x3F1  // worker arg
.EQU BOOT_CTRL                0x3C0  // sbc rw
.EQU BOOT_CTRL_BOOT_BIT       0x000  // BOOT_CTRL[0:0]
.EQU BOOT_CTRL_BUS_ERR_BIT    0x001  // BOOT_CTRL[1:1]
.EQU FLASH_ADDR               0x3C4  // sbc w
.EQU FLASH_DATA               0x3C8  // sbc r
.EQU IC_VECTOR                0x3CC  // intc r
.EQU IC_ENABLE                0x3D0  // intc rw
.EQU IC_ENABLE_EN_FRAME_BIT   0x000  // IC_ENABLE[0:0]
.EQU IC_ENABLE_EN_DMA_BIT     0x001  // IC_ENABLE[1:1]
.EQU IC_ENABLE_EN_CLUSTER_BIT 0x002  // IC_ENABLE[2:2]
.EQU IC_CLR_FRAME             0x3D4  // intc w
.EQU IC_CLR_DMA               0x3D8  // intc w
.EQU IC_CLR_CL                0x3DC  // intc w
.EQU DMA_DST                  0x3E0  // dma w
.EQU DMA_STAT                 0x3E4  // dma rw
.EQU DMA_STAT_FULL_BIT        0x000  // DMA_STAT[0:0]
.EQU DMA_STAT_BUSY_BIT        0x001  // DMA_STAT[1:1]
.EQU DMA_STAT_OVF_BIT         0x002  // DMA_STAT[2:2]
.EQU DMA_STAT_ERR_BIT         0x003  // DMA_STAT[3:3]
.EQU CC_PROG                  0x3E8  // cc w
.EQU CC_FRAME                 0x3EC  // cc w
.EQU CC_START                 0x3F0  // cc w
.EQU CC_STAT                  0x3F4  // cc rw
.EQU CC_STAT_LOADED_BIT       0x000  // CC_STAT[0:0]
.EQU CC_STAT_BUSY_BIT         0x001  // CC_STAT[1:1]
.EQU CC_STAT_DONE_BIT         0x002  // CC_STAT[2:2]
.EQU CC_STAT_TIMEOUT_BIT      0x003  // CC_STAT[3:3]
.EQU GPIO_OUT                 0x3F8  // gpio rw
.EQU GPIO_IN                  0x3FC  // gpio r
.EQU GPIO_IN_RUN_BIT          0x000  // GPIO_IN[0:0]
.EQU IRQ_FRAME_NUM            0x000  // irq
.EQU IRQ_FRAME_VEC            0x1F0  // irq
.EQU IRQ_DMA_NUM              0x001  // irq
.EQU IRQ_DMA_VEC              0x1F4  // irq
.EQU IRQ_CLUSTER_NUM          0x002  // irq
.EQU IRQ_CLUSTER_VEC          0x1F8  // irq
