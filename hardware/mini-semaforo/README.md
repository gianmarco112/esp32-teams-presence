# Mini semaforo a LED singoli

Variante hardware per visualizzare Microsoft Teams con tre LED standard da 5 mm. Non richiede strip RGB indirizzabili.

- [Schema collegamenti](wiring.md)
- [Case parametrico OpenSCAD](case.scad)

Il case è dimensionato come punto di partenza per ESP32 DevKit V1 / WROOM-32D a 30 pin e tre LED da 5 mm. Verificare sempre le misure effettive della propria scheda prima di stampare: esistono DevKit con dimensioni e posizione USB differenti.

## Stampa

- Materiale: PLA o PETG
- Layer: 0,20 mm
- Pareti: 3
- Riempimento: 15–20%
- Supporti: non necessari per l'orientamento con fondo sul piatto
- Stampare due parti: `part="body"` e `part="lid"`

Nel file OpenSCAD impostare `part="lid"` per esportare il coperchio; lasciare `part="body"` per il corpo.
