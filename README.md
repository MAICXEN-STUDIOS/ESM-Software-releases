# nuXmv Studio — MAICXEN EDGE

Ambiente desktop multipiattaforma (macOS e Windows) per la modellazione, visualizzazione live e verifica formale di **Extended State Machines (ESM)**, **Büchi Automata** e **Timed / Asynchronous Automata (UPPAAL)**, sviluppato da **MAICXEN EDGE** ([edge.maicxen.it](https://edge.maicxen.it) · `edge@maicxen.it`).

---

## Funzionalità principali

- **Editor `.smv` & `.xml` (Monaco):** syntax highlighting dedicato, diagnostica live, jump-to-line bidirezionale tra codice e grafo.
- **Visualizzatore ESM Planare Interattivo:** layout automatico anti-incrocio con routing planare a intersezioni minime, selezione interattiva delle variabili di stato per modulo (auto, singola, prodotto raggiungibile o combinatorio), gestione semantica dei rami di fallback `case ... TRUE` (nascosto / `else` / condizione esplicita residua), guardie/azioni, **uscite di Moore e Mealy** ($\lambda(q, u)$ sugli archi) e **blocchi combinatori stateless** con equazioni cliccabili, composizione multi-modulo automatica con frecce di interconnessione, trascinamento libero di card ed estremi degli archi, esportazione SVG/PNG.
- **Verifica Formale Integrata (`nuXmv 2.1.0`):** motore di compilazione, verifica (`check_fsm`, `INVARSPEC` / `LTLSPEC` / `CTLSPEC`) e simulazione completamente integrato nel pacchetto per macOS (Universal `arm64` + `x64`) e Windows (`x64`), pronto all'uso senza alcuna configurazione esterna. Include **Simulazione Interattiva Guidata** (sincrona e **asincrona a interleaving** per modelli `.smv` con `process` / `FAIRNESS running` o scheduler espliciti), valutazione istantanea delle **uscite combinatorie & Mealy**, **Trace Highlighter** passo-passo e **Diagramma Lasso** per controesempi di liveness.
- **Büchi Automaton Studio:** creazione/gestione DBA, NBA e GBA (`FAIRNESS`/`JUSTICE`), traduttore automatico **LTL → Büchi (`LTL2BA`)**, **Prodotto Sincrono $M \times \mathcal{B}$**, test di vuotezza tramite SCC con testimone lasso e verifica di parole $\omega$-periodiche.
- **Fairness & Contratti:** attivazione/disattivazione rapida delle clausole `FAIRNESS` / `JUSTICE` (weak) e `COMPASSION` (strong) direttamente dalla console.
- **Timed & Asynchronous Automata (UPPAAL `.xml`):** visualizzazione di clock, invarianti di location, location `Urgent (U)` / `Committed (C)`, canali di sincronizzazione (`ch! / ch?`), **Simulatore di Interleaving Asincrono**, **Clock Zones 2D (DBM)** e verificatore simbolico TCTL integrato (nessuna installazione esterna di UPPAAL richiesta).
- **Aggiornamenti Automatici da GitHub:** rilevamento automatico di nuove release con notifica pop-up e installazione/riavvio automatici.

---

## Installazione

### macOS (Apple Silicon & Intel)

#### Metodo consigliato (1 comando da Terminale, senza avviso Gatekeeper)
```bash
curl -fsSL https://raw.githubusercontent.com/MAICXEN-STUDIOS/ESM-Software-releases/main/install-mac.sh | bash
```
Lo script rileva automaticamente l'architettura (`arm64` o `x64`), scarica l'ultima release da GitHub, installa `nuXmv Studio.app` in `/Applications` e rimuove eventuali attributi di quarantena. Gli aggiornamenti successivi vengono rilevati e installati automaticamente dall'app (senza alcun token).

#### Installazione manuale da `.dmg`
1. Scarica il file `.dmg` per la tua architettura (`mac-arm64.dmg` su Apple Silicon, `mac-x64.dmg` su Intel) dalla pagina [**Releases**](https://github.com/MAICXEN-STUDIOS/ESM-Software-releases/releases/latest).
2. Apri il `.dmg` e trascina **nuXmv Studio.app** nella cartella **Applicazioni**.
3. Poiché la build usa firma ad-hoc (senza notarizzazione Apple a pagamento), alla **sola prima apertura** dopo il download da browser esegui nel Terminale:
   ```bash
   xattr -cr "/Applications/nuXmv Studio.app"
   ```

### Windows (x64)
1. Scarica `nuXmv Studio-*-win-x64-setup.exe` dalla pagina [**Releases**](https://github.com/MAICXEN-STUDIOS/ESM-Software-releases/releases/latest).
2. Avvia l'installer (se compare Windows SmartScreen, seleziona *Ulteriori informazioni → Esegui comunque*).

---

## Sviluppo locale

```bash
cd nuxmv-studio
npm ci
npm run typecheck
npm test
npm run dev
```

---

© 2026 **MAICXEN EDGE** — MAICXEN Studios · [edge.maicxen.it](https://edge.maicxen.it) · `edge@maicxen.it`
