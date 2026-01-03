# EA-Agent-MT5

Dieses Repository enthält einen sehr einfachen Expert Advisor (EA) für MetaTrader 5, der ausschließlich auf dem Währungspaar **CHF/JPY** handelt. Der EA platziert automatisch eine Kauforder um **01:00** Serverzeit und eine Verkaufsorder um **01:30** Serverzeit an den Wochentagen **Montag, Dienstag, Donnerstag und Freitag**.

## Nutzung
1. Öffne MetaTrader 5 und klicke auf **Datei → Öffnen des Datenordners**.
2. Lege die Datei `CHFJPY_ScheduledEA.mq5` im Verzeichnis `MQL5/Experts` ab.
3. Kompiliere den EA im MetaEditor und ziehe ihn anschließend auf einen Chart.
4. Stelle sicher, dass Algorithmic Trading aktiviert ist und der Server die Symbolbezeichnung `CHFJPY` verwendet (ggf. den Input `TradeSymbol` anpassen).

## Parameter
- **TradeSymbol**: Symbol, das gehandelt werden soll (Standard: `CHFJPY`).
- **LotSize**: Handelsvolumen der Orders.
- **Slippage**: Maximale Abweichung in Punkten.
- **MagicNumber**: Eindeutige Kennung für die vom EA platzierten Trades.

Der EA verwendet einen Timer, um die geplanten Zeiten auch bei geringer Marktaktivität zuverlässig zu treffen, und sorgt dafür, dass pro Tag nur eine Kauf- und eine Verkaufsorder gemäß dem Zeitplan platziert wird.
