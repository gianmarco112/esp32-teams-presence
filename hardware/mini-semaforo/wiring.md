# Mini semaforo – cablaggio

Questa variante usa tre LED singoli standard (non WS2812B): verde, giallo e rosso.

## Collegamenti

| ESP32-WROOM-32D | Componente | Collegamento |
|---|---|---|
| GPIO25 | LED verde | GPIO25 → resistenza 220–330 Ω → anodo (+) |
| GPIO26 | LED giallo | GPIO26 → resistenza 220–330 Ω → anodo (+) |
| GPIO27 | LED rosso | GPIO27 → resistenza 220–330 Ω → anodo (+) |
| GND | Tutti i LED | Catodi (−) collegati a GND comune |

Usa una resistenza **per ogni LED**. Non collegare mai un LED direttamente a un GPIO senza resistenza. La variante è progettata per LED standard a bassa corrente, alimentati dai GPIO a 3,3 V; non collegare strip a 5 V a questi pin.

## Abilitazione firmware

In `include/config.h`:

```cpp
#define LED_OUTPUT_DISCRETE 1
#define LED_GREEN_PIN 25
#define LED_YELLOW_PIN 26
#define LED_RED_PIN 27
```

Per tornare alla striscia WS2812B imposta `LED_OUTPUT_DISCRETE 0`.

### Mappatura semaforo

- Available → verde
- Away / BeRightBack → giallo
- Busy / DoNotDisturb / Error → rosso
- Offline → spenti

La variante discreta usa luce fissa: geometria, effetti e luminosità della striscia indirizzabile non si applicano. Le sequenze diagnostiche vengono semplificate ai tre indicatori.
