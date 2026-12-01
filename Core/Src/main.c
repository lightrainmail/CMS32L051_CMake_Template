#include "main.h"
#include "gpio.h"

enum {
    TICKS_PER_SECOND = 1000u,
    LED_INTERVAL_MS = 250u
};

volatile uint32_t tick_ms;

void SysTick_Handler(void)
{
    ++tick_ms;
}

int main(void)
{
#ifdef CMS32L051_EVB_LED
    uint32_t last_toggle = 0u;

    PORT_SetBit(PORT7, PIN1);
    PORT_ClrBit(PORT7, PIN2);
    PORT_Init(PORT7, PIN1, OUTPUT);
    PORT_Init(PORT7, PIN2, OUTPUT);
#endif

    SystemCoreClockUpdate();
    if (SysTick_Config(SystemCoreClock / TICKS_PER_SECOND) != 0u) {
        for (;;) {
            __WFI();
        }
    }

    for (;;) {
#ifdef CMS32L051_EVB_LED
        uint32_t now = tick_ms;
        if ((uint32_t)(now - last_toggle) >= LED_INTERVAL_MS) {
            PORT_ToggleBit(PORT7, PIN1);
            PORT_ToggleBit(PORT7, PIN2);
            last_toggle = now;
        }
#endif
        __WFI();
    }
}
