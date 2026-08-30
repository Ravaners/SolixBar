# Changelog

## Unreleased

## 0.7.2 - 2026-08-30

- DE: Das eigentliche Startmotiv wurde innerhalb des unveraenderten 500 × 420-Punkte-Fensters von 220 × 220 auf 300 × 300 Punkte vergroessert. Kompaktere Abstaende nutzen die vorhandene Flaeche fuer das Motiv statt fuer einen groesseren Rahmen.
- EN: The actual startup artwork has been enlarged from 220 × 220 to 300 × 300 points inside the unchanged 500 × 420-point window. More compact spacing uses the existing area for the artwork rather than a larger frame.
- DE: Das Motiv erscheint weich vergroessert und pulsiert dezent; ein eigener Blitz ueber dem Akku leuchtet und pulsiert. Bei aktivierter macOS-Einstellung „Bewegung reduzieren“ bleibt die Darstellung statisch.
- EN: The artwork scales in smoothly and pulses gently; a dedicated bolt over the battery glows and pulses. The presentation remains static when macOS Reduce Motion is enabled.
- DE: Der Startbildschirm bleibt mindestens 7 Sekunden sichtbar und blendet danach sauber aus.
- EN: The startup screen remains visible for at least 7 seconds and then fades out cleanly.
- DE: Sekundaertexte, Diagrammachsen und schwache Statusangaben sind im Dunkelmodus nochmals heller; helle Darstellung, Farbbedeutungen, Messwerte, Aufbau und Bedienung bleiben unveraendert.
- EN: Secondary text, graph axes, and subdued status values are brighter again in dark mode; light mode, color meanings, readings, layout, and interaction remain unchanged.
- DE: Dokumentation, Homepage, Dunkelmodus- und Startbild-Vorschauen sowie Release-Pruefungen wurden fuer Version 0.7.2 aktualisiert.
- EN: Documentation, homepage, dark-mode and startup previews, and release checks have been updated for version 0.7.2.

## 0.7.1 - 2026-08-29

- DE: Das Startfenster wurde von 360 × 280 auf 500 × 420 Punkte vergroessert; das freigegebene Solar-, Haus- und Akku-Motiv erscheint jetzt mit 220 × 220 statt 112 × 112 Punkten.
- EN: The startup window has been enlarged from 360 × 280 to 500 × 420 points; the approved solar, home, and battery artwork now appears at 220 × 220 instead of 112 × 112 points.
- DE: Der Startbildschirm bleibt mindestens 2,5 statt 0,85 Sekunden sichtbar. Der weitere App-Start, Messwerte, Aktualisierung, Farben, Aufbau und Bedienablauf bleiben unveraendert.
- EN: The startup screen remains visible for at least 2.5 instead of 0.85 seconds. The remaining app startup, readings, refresh behavior, colors, layout, and interaction flow remain unchanged.
- DE: Dokumentation, Homepage, Startbild-Vorschau und Release-Pruefungen wurden fuer Version 0.7.1 aktualisiert.
- EN: Documentation, homepage, startup preview, and release checks have been updated for version 0.7.1.

## 0.7.0 - 2026-08-29

- DE: Der Dunkelmodus verwendet jetzt in Dashboard, Einstellungen, Warnungen, Vorschauen und Verlauf durchgehend adaptive Hochkontrastfarben. Texte, semantische Farben und Diagrammlinien erreichen auf den geprueften hellen und dunklen Flaechen mindestens 4,5:1 Kontrast.
- EN: Dark mode now uses adaptive high-contrast colors throughout the dashboard, settings, warnings, previews, and history views. Text, semantic colors, and graph lines reach at least 4.5:1 contrast on the tested light and dark surfaces.
- DE: AppKit-Ebenen loesen dynamische Farben passend zur tatsaechlichen Fensterdarstellung auf und aktualisieren sich bei einem Wechsel des Erscheinungsbilds sofort. Messwerte, Farbbedeutungen, Reihenfolge und Bedienablauf bleiben unveraendert.
- EN: AppKit layers now resolve dynamic colors against the window's actual appearance and update immediately when the appearance changes. Readings, color meanings, ordering, and interaction flow remain unchanged.
- DE: Beim Start erscheint sofort ein neues SolixBar-Startfenster mit dem freigegebenen Solar-, Haus- und Akku-Motiv, Versionsanzeige und Ladeindikator, bis die Menueleisten-App bereit ist.
- EN: A new SolixBar startup window now appears immediately with the approved solar, home, and battery artwork, version label, and progress indicator until the menu bar app is ready.
- DE: Automatische Kontrastpruefungen, Paketpruefung, Homepage, Dokumentation und Screenshots wurden fuer Version 0.7.0 erweitert.
- EN: Automated contrast checks, package verification, homepage, documentation, and screenshots have been expanded for version 0.7.0.

## 0.6.1 - 2026-08-10

- DE: Die Homepage erklaert jetzt direkt bei der Sprachauswahl, dass Arabisch wegen der dafuer notwendigen und noch nicht geprueften Rechts-nach-links-Darstellung derzeit nicht enthalten ist.
- EN: The homepage now explains directly beside the language selection that Arabic is not currently included because its required right-to-left layout has not yet been fully verified.
- DE: App-Funktionen, Messwerte, Aktualisierung, Layout und die vorhandenen 20 Uebersetzungen bleiben unveraendert.
- EN: App features, readings, refresh behavior, layout, and the existing 20 translations remain unchanged.

## 0.6.0 - 2026-08-10

- DE: SolixBar ist jetzt vollstaendig in 20 Sprachen bedienbar: Deutsch, Englisch, Franzoesisch, Spanisch, Italienisch, Niederlaendisch, Polnisch, Portugiesisch, Tschechisch, Daenisch, Schwedisch, Norwegisch, Finnisch, Russisch, vereinfachtes und traditionelles Chinesisch, Japanisch, Koreanisch, Tuerkisch und Rumaenisch.
- EN: SolixBar is now fully usable in 20 languages: German, English, French, Spanish, Italian, Dutch, Polish, Portuguese, Czech, Danish, Swedish, Norwegian, Finnish, Russian, Simplified and Traditional Chinese, Japanese, Korean, Turkish, and Romanian.
- DE: Menues, Einstellungen, Warnungen, Hilfetexte, Vorschauen, Diagramme, Statusangaben, Benachrichtigungen sowie relative und formatierte Zeitangaben verwenden gemeinsam den zentralen Sprachkatalog.
- EN: Menus, settings, warnings, help text, previews, graphs, status values, notifications, and relative or formatted time labels now share the central language catalog.
- DE: Eine automatische Vollstaendigkeitspruefung kontrolliert 213 Textschluessel, alle direkten Sprachspalten und dynamische Platzhalter. Fehlende oder leere Uebersetzungen stoppen die Pruefung.
- EN: An automated completeness check validates 213 text keys, every direct language column, and dynamic placeholders. Missing or empty translations fail the check.
- DE: Die gebuendelte Python-Laufzeit schreibt beim Abruf keine Cache-Dateien mehr in das signierte App-Bundle; die Signatur bleibt deshalb auch nach echten SOLIX-Aktualisierungen gueltig.
- EN: The bundled Python runtime no longer writes cache files into the signed app bundle during refreshes, so the signature remains valid after real SOLIX updates.
- DE: Authentifizierungs- und MQTT-Laufzeitdaten werden ausschliesslich im privaten Application-Support-Ordner gespeichert. Die Paketpruefung blockiert Authentifizierungs-, Python-Cache- und persoenliche Laufzeitdateien im App-Bundle und Release-ZIP.
- EN: Authentication and MQTT runtime data are stored exclusively in the private Application Support folder. Packaging checks block authentication, Python-cache, and personal runtime files from the app bundle and release ZIP.
- DE: Messwerte, Aktualisierungslogik, Farben, Symbole, Anordnung und Bedienablauf bleiben unveraendert.
- EN: Readings, refresh logic, colors, symbols, layout, and interaction flow remain unchanged.

## 0.5.6 - 2026-08-08

- DE: Der fehlerhafte PV-Gesamtaufruf wurde korrigiert. SolixBar prueft nacheinander PV-Geraetejahre, Anlagenjahre und historische Tagesertraege; der bisherige ungueltige Bibliotheksaufruf konnte keinen Gesamtwert liefern und liess die App unbemerkt beim lokalen Messwert bleiben.
- EN: The faulty PV-total request has been corrected. SolixBar now checks PV-device years, site years, and historical daily yields in sequence; the previous invalid library call could not return a total and silently left the app on its local measurement.
- DE: Verfuegbare Gesamtwerte sowie ein von Anker bestaetigtes Nichtverfuegbar werden sechs Stunden privat zwischengespeichert. Ohne API-Gesamtwert zaehlt SolixBar weiterhin fortlaufende Messungen; fuer zuvor fehlende Zeitraeume bleibt der manuelle Gesamtstartwert erforderlich. Das Log kennzeichnet die verwendete Quelle.
- EN: Available totals and a confirmed unavailable result from Anker are cached privately for six hours. Without an API total, SolixBar continues ongoing measurements; a manual total starting value remains necessary for previously missing periods. The log identifies the source used.
- DE: Laufende Echtzeit-Telemetrie wird innerhalb ihres Fuenf-Minuten-Fensters wiederverwendet. Dadurch entfallen unnoetige MQTT-Verbindungen und doppelte Anlagenabrufe, ohne Akku, PV, Hauslast, Netz oder Fluss getrennt zu aktualisieren.
- EN: Active real-time telemetry is reused within its five-minute window. This avoids unnecessary MQTT connections and duplicate site requests without refreshing battery, solar, home load, grid, or flow separately.
- DE: Ein aktivierter, aber veralteter Autostart-Eintrag wird automatisch auf die tatsaechlich laufende App korrigiert. Gleichzeitige macOS-Aufwachsignale werden zusammengefasst, damit nur eine Wiederherstellung startet.
- EN: An enabled but outdated autostart entry is automatically corrected to the app that is actually running. Simultaneous macOS wake signals are coalesced so only one recovery starts.
- DE: Layout, Farben, Symbole, Einstellungen und Bedienablauf bleiben unveraendert; vorhandene Screenshots gelten weiterhin.
- EN: Layout, colors, symbols, settings, and interaction flow remain unchanged; existing screenshots remain current.

## 0.5.5 - 2026-07-30

- DE: Der direkte SOLIX-Abruf fordert jetzt fuer alle unterstuetzten Geraete der Anlage Echtzeitdaten an und liest anschliessend die gemeinsame Anlagenansicht erneut. Dadurch werden Akku, PV, Hauslast, Netz und Akku-Fluss zusammen aktualisiert, auch wenn die normale Anker-Cloud-Uebersicht zuvor alte Werte geliefert hat.
- EN: Direct SOLIX refreshes now request real-time data from every supported system device and then reload the combined system view. Battery, solar, home load, grid, and battery flow therefore update together even when the regular Anker cloud overview previously returned stale values.
- DE: Der direkt empfangene Echtzeit-Akkustand hat Vorrang vor einem aelteren Cloudwert; bei Geraeten oder Konten ohne Echtzeitunterstuetzung bleibt der bisherige Cloud-Abruf als Rueckfall erhalten.
- EN: A directly received real-time battery level takes precedence over an older cloud value; the existing cloud retrieval remains available as a fallback for devices or accounts without real-time support.
- DE: Eine unabhaengige Aktualisierungsueberwachung erkennt ausgebliebene Zeitgeber und Abrufe, die laenger als 60 Sekunden festhaengen. Manuelles Aktualisieren bricht einen solchen Abruf jetzt wirklich ab und startet mit einer frischen Verbindung neu.
- EN: An independent refresh watchdog detects missed timers and fetches stuck for more than 60 seconds. Manual refresh now actually cancels such a fetch and restarts it with a fresh connection.
- DE: Neben dem vollstaendigen Aufwachen werden auch Bildschirm-Aufwachen und eine wieder aktive macOS-Sitzung erkannt, damit nach Ruhephasen sofort wieder aktuelle Daten abgerufen werden.
- EN: In addition to a full system wake, screen wake and a reactivated macOS session are detected so current data is fetched immediately after idle periods.
- DE: Layout, Farben, Symbole, Reihenfolge und bestehende Screenshots bleiben unveraendert; 0.5.5 korrigiert ausschliesslich die Zuverlaessigkeit und Aktualitaet aller Messwerte.
- EN: Layout, colors, symbols, ordering, and existing screenshots remain unchanged; 0.5.5 only corrects the reliability and freshness of all readings.

## 0.5.4 - 2026-07-22

- DE: Das App-Symbol der normalen macOS-Menueleiste laesst sich jetzt zuverlaessig ausblenden, auch wenn die abgedockte Leiste geoeffnet ist. Die abgedockte Leiste behaelt weiterhin ihre eigene, unabhaengige Symbol-Einstellung.
- EN: The regular macOS menu bar app icon can now be hidden reliably even while the detached bar is open. The detached bar continues to use its own independent icon setting.
- DE: Eine neue Logikpruefung deckt alle Kombinationen aus sichtbarem oder ausgeblendetem Menueleisten-Symbol und geoeffneter oder geschlossener abgedockter Leiste ab, damit die beiden Einstellungen nicht erneut gekoppelt werden.
- EN: A new logic check covers every combination of a shown or hidden menu bar icon and an open or closed detached bar so the two settings cannot become coupled again.
- DE: Layout, Farben, Symbole, Reihenfolge und bestehende Screenshots bleiben unveraendert; korrigiert wurde ausschliesslich die bereits vorhandene Sichtbarkeitseinstellung.
- EN: Layout, colors, symbols, ordering, and existing screenshots remain unchanged; only the existing visibility setting was corrected.

## 0.5.3 - 2026-07-18

- DE: Voruebergehende Abruffehler behalten die letzten gueltigen Messwerte bis zu zwei automatische Versuche lang sichtbar. Erst bei anhaltenden Fehlern wechselt die App in den echten Offline-Zustand; der Fehler bleibt im Menue nachvollziehbar.
- EN: Temporary fetch failures keep the latest valid readings visible for up to two automatic attempts. The app only switches to a genuine offline state when failures persist, while the error remains visible in the menu.
- DE: Direkter SOLIX-Abruf und lokale JSON-Befehle schreiben ihre Ausgabe jetzt in private temporaere Dateien. Dadurch koennen grosse Ausgaben den Prozess nicht mehr durch einen vollen Pipe-Puffer blockieren; Timeouts beenden festhaengende Prozesse verlaesslich und unterscheiden SOLIX-Abruf und JSON-Befehl korrekt.
- EN: Direct SOLIX refreshes and local JSON commands now write output to private temporary files. Large output can no longer block the process through a full pipe buffer; timeouts reliably stop stuck processes and correctly distinguish SOLIX refreshes from JSON commands.
- DE: Bei Anlagen mit mehreren PV-Wechselrichtern werden die einzelnen echten PV-Gesamtwerte nun eindeutig gesammelt und addiert. Numerische API-Statuswerte koennen die gesamte Aktualisierung nicht mehr durch einen JSON-Typfehler abbrechen.
- EN: For systems with multiple PV inverters, the individual real PV lifetime totals are now collected uniquely and added together. Numeric API status values can no longer abort an entire refresh with a JSON type mismatch.
- DE: Die Verlaufshistorie behaelt den letzten Tag in voller Aufloesung und verdichtet aeltere Werte auf Fuenf-Minuten-Punkte. Damit stehen die angebotenen 7- und 30-Tage-Bereiche auch bei kurzen Aktualisierungsintervallen zur Verfuegung, statt nach 2.000 Punkten vorzeitig abzubrechen.
- EN: History keeps the latest day at full resolution and compacts older readings into five-minute samples. This preserves the offered 7- and 30-day ranges even with short refresh intervals instead of cutting them off after 2,000 points.
- DE: Ein manueller Korrekturwert fuer „Heute“ gilt nur noch fuer den Kalendertag seiner Eingabe und wird danach automatisch entfernt. Negative oder ungueltige Tages- und Gesamtstartwerte werden nicht mehr uebernommen.
- EN: A manual “Today” correction now applies only to the calendar day on which it was entered and is then removed automatically. Negative or invalid daily and total starting values are no longer accepted.
- DE: Log-, Verlauf-, Cache- und Ertragsdateien erhalten konsequent private Dateirechte. Die Release-Pruefung schliesst Zugangsdaten, Schluessel, Logs und lokale Laufzeitdaten ausdruecklich aus; JSON-URLs akzeptieren nur HTTP(S) und melden fehlerhafte HTTP-Antworten klar.
- EN: Log, history, cache, and yield files now consistently use private permissions. Release verification explicitly excludes credentials, keys, logs, and local runtime data; JSON URLs accept HTTP(S) only and clearly report failed HTTP responses.
- DE: Layout, Farben, Symbole und bestehende Screenshots bleiben unveraendert, da 0.5.3 ausschliesslich Logik, Zuverlaessigkeit und Datenschutz korrigiert.
- EN: Layout, colors, symbols, and existing screenshots remain unchanged because 0.5.3 only corrects logic, reliability, and privacy.

## 0.5.2 - 2026-07-14

- DE: „Heute“ verwendet jetzt vorrangig den echten Tagesertrag aus der SOLIX-Energieanalyse. API-Nullwerte werden nicht mehr zwischengespeichert und verdecken keine späteren gültigen Werte mehr.
- EN: “Today” now prioritizes the real daily yield from SOLIX energy analysis. Zero API responses are no longer cached and can no longer mask later valid values.
- DE: Der bisher irrtümlich verwendete Gesamtstatistik-Aufruf wurde durch den passenden PV-Gesamt-Endpunkt ersetzt. Ein echter Gesamtwert darf den bisherigen lokalen Schätzwert beim ersten Abruf auch nach unten korrigieren; manuelle Startwerte bleiben ausdrücklich vorrangig.
- EN: The previously incorrect total-statistics call has been replaced with the proper PV lifetime-total endpoint. On first retrieval, a real total may also correct the previous local estimate downward; explicit manual starting values continue to take priority.
- DE: Direkter SOLIX-Login, lokaler JSON-Befehl und JSON-URL führen denselben realen Gesamtertrag jetzt gemeinsam fort. Beim Update werden nacheinander entstandene reale Zählersegmente addiert und eindeutige Lücken seit dem Datenquellenwechsel nachgetragen; Demo-Daten bleiben vollständig getrennt.
- EN: Direct SOLIX login, local JSON command, and JSON URL now continue the same real cumulative yield. The update adds consecutive real counter segments and recovers unambiguous gaps since the data-source transition, while demo data remains completely separate.
- DE: Eindeutige Messlücken innerhalb desselben Tages werden bei vorhandener Solarleistung bis maximal acht Stunden vorsichtig rekonstruiert. „Heute“ verwendet bei fehlendem API-Wert zusätzlich den lokalen Verlauf; Nacht-, Sonnenaufgangs- und noch längere Lücken bleiben ausgeschlossen.
- EN: Unambiguous measurement gaps within the same day are conservatively reconstructed for up to eight hours when solar generation is present. “Today” additionally uses local history when the API value is unavailable; overnight, sunrise, and longer gaps remain excluded.
- DE: Oberfläche, adaptive Farben und vorhandene Screenshots bleiben unverändert, da dieses Update ausschließlich die Ertragsberechnung korrigiert.
- EN: The interface, adaptive colors, and existing screenshots remain unchanged because this update only corrects yield calculation.

## 0.5.1 - 2026-07-14

- DE: Die normale macOS-Menüleiste bleibt jetzt auch bei geöffneter abgedockter Leiste vollständig konfigurierbar. Häkchen und Reihenfolge aus dem Reiter „Menüleiste“ werden sofort sichtbar, während der Reiter „Abgedockt“ weiterhin ausschließlich die abgedockte Leiste steuert.
- EN: The regular macOS menu bar now remains fully configurable while the detached bar is open. Checkboxes and ordering from the Menu Bar tab are reflected immediately, while the Detached tab continues to control only the detached bar.
- DE: Jeder auswählbare Messwert und jede individuelle Warnung besitzt jetzt ein sichtbares Fragezeichen mit einer verständlichen deutschen oder englischen Funktionsbeschreibung.
- EN: Every selectable metric and individual warning now has a visible question-mark control with a clear German or English explanation.
- DE: Die bestehende adaptive Farbgebung und alle Semantikfarben wurden unverändert beibehalten.
- EN: The existing adaptive color scheme and all semantic colors remain unchanged.

## 0.5.0 - 2026-07-14

- DE: Menüleiste und abgedockte Leiste besitzen jetzt getrennte Einstellungen für Auswahl und Reihenfolge aller Messwerte. Pfeiltasten verschieben Einträge direkt, und jede Änderung erscheint sofort in einer Live-Vorschau sowie in der aktiven Leiste.
- EN: The menu bar and detached bar now have separate settings for selecting and ordering every metric. Arrow buttons move items directly, and each change appears immediately in a live preview and the active bar.
- DE: Ein eigener Reiter bündelt App-Symbol, Bezeichnungen, Symbole, Energiefluss, Skalierung und Fixierung der abgedockten Leiste. Bestehende Einstellungen werden beim ersten Start übernommen.
- EN: A dedicated tab groups app icon, labels, symbols, energy flow, scale, and locking for the detached bar. Existing settings are inherited on first launch.
- DE: Der neue Warnungs-Reiter bietet individuell aktivierbare Grenzwerte und Mindestdauern für niedrigen Akkustand, Solar-Einbruch, hohe Hauslast, Netzbezug, Einspeisung sowie Akku-Ladung und -Entladung.
- EN: The new Warnings tab provides individually enabled thresholds and minimum durations for low battery, solar drop, high home load, grid import, grid export, battery charging, and battery discharging.
- DE: Solar-Einbrüche werden gegen den höchsten Solarwert der letzten 30 Minuten bewertet; eine Mindestleistung von 100 W verhindert Nachtwarnungen. Jede macOS-Mitteilung wird erst nach Normalisierung erneut ausgelöst.
- EN: Solar drops are evaluated against the highest solar value from the previous 30 minutes; a 100 W minimum baseline prevents nighttime alerts. Each macOS notification is rearmed only after values return to normal.
- DE: Die bestehende adaptive Farbgebung, die Semantikfarben, Symbole und der dunkle Glas-Hintergrund der abgedockten Leiste bleiben unverändert.
- EN: The existing adaptive color scheme, semantic colors, symbols, and dark glass background of the detached bar remain unchanged.

## 0.4.2 - 2026-07-14

- DE: SOLIX-Mail und Passwort werden ohne Schlüsselbund-Abfrage AES-verschlüsselt im privaten Application-Support-Ordner gespeichert. Nach dem Update müssen die Zugangsdaten einmal neu eingegeben werden.
- EN: SOLIX email and password are stored AES-encrypted in the private Application Support folder without a Keychain prompt. Credentials must be entered once again after updating.

## 0.4.1 - 2026-07-13

- DE: Nach dem Aufwachen des Macs wartet SolixBar kurz auf die Netzwerkverbindung und wiederholt einen fehlgeschlagenen Abruf automatisch nach 8 und 20 Sekunden.
- EN: After the Mac wakes, SolixBar briefly waits for networking and automatically retries a failed fetch after 8 and 20 seconds.
- DE: Waehrend der automatischen Wiederherstellung nach dem Aufwachen loescht ein voruebergehender Abruffehler nicht mehr die letzten gueltigen Messwerte. Nach allen erfolglosen Wiederholungen wird ein echter Offline-Zustand weiterhin angezeigt.
- EN: During automatic recovery after wake, a temporary fetch failure no longer clears the last valid measurement. A genuine offline state is still shown after all retries fail.
- DE: Aktualisierungswuensche waehrend eines bereits laufenden Abrufs werden vorgemerkt und anschliessend automatisch ausgefuehrt.
- EN: Refresh requests received while another fetch is running are queued and executed automatically afterwards.

## 0.4.0 - 2026-07-12

- DE: Der direkte SOLIX-Modus ist portabel: Die App verwendet keine persoenlichen Projektpfade mehr und das Release-Bundle enthaelt Helper, Python-Laufzeit und benoetigte Module.
- EN: Direct SOLIX mode is portable: the app no longer uses personal project paths, and the release bundle includes the helper, Python runtime, and required modules.
- DE: SOLIX-Mail und Passwort werden ausschliesslich in der macOS-Keychain gespeichert; die bisherige Klartextdatei wird nicht mehr verwendet.
- EN: SOLIX email and password are stored exclusively in the macOS Keychain; the former plaintext credentials file is no longer used.
- DE: Teure Tages- und Gesamtstatistiken werden fuer 10 beziehungsweise 15 Minuten zwischengespeichert. Wiederholte Fehler verlaengern das Abrufintervall automatisch bis maximal 30 Minuten.
- EN: Expensive daily and total statistics are cached for 10 and 15 minutes respectively. Repeated failures automatically increase the refresh interval up to 30 minutes.
- DE: Verlauf und Ertragsakkumulatoren liegen jetzt als atomar gespeicherte Dateien im Application-Support-Ordner statt in UserDefaults; bestehende Daten werden einmalig migriert.
- EN: History and yield accumulators now use atomically written files in Application Support instead of UserDefaults; existing data is migrated once.
- DE: Unsichtbare Zusatzfenster werden nach einem Abruf nicht mehr unnoetig neu aufgebaut, und das Logging verwendet einen wiederverwendeten Zeitformatierer.
- EN: Hidden auxiliary windows are no longer rebuilt unnecessarily after a refresh, and logging reuses its timestamp formatter.
- DE: Der Release-Prozess baut optimiert, bindet die portable SOLIX-Laufzeit ein, signiert das gesamte Bundle ad hoc, prueft Version und Python-Module und erzeugt das versionierte ARM64-Archiv automatisch.
- EN: The release process builds with optimization, embeds the portable SOLIX runtime, ad-hoc signs the complete bundle, validates version and Python modules, and creates the versioned ARM64 archive automatically.
- DE: Automatische Kernpruefungen testen Ertragsintegration und Zeitluecken; die CI validiert zusaetzlich Build, Helper-Syntax und Release-Metadaten. Homepage, Dokumentation und Screenshots wurden fuer 0.4.0 aktualisiert.
- EN: Automated core checks test yield integration and time gaps; CI additionally validates the build, helper syntax, and release metadata. Homepage, documentation, and screenshots were updated for 0.4.0.

## 0.3.20 - 2026-07-10

- DE: Das Schliesskreuz der abgedockten Leiste wird ausgeblendet, sobald die Leiste fixiert ist. Beim Entfixieren erscheint es sofort wieder; die Leistenbreite passt sich jeweils automatisch an.
- EN: The detached slim bar's close button is hidden while the bar is locked. It returns immediately when the bar is unlocked, and the bar width adjusts automatically in both states.

## 0.3.19 - 2026-07-10

- DE: Die Farbe der SF-Symbole in der abgedockten Leiste wird jetzt aus dem unmittelbar folgenden Messwert (`Akku`, `PV`, `Last`, `Netz` oder `Fluss`) bestimmt. Dadurch bleiben Sonne, Haus, Netzstecker und Fluss-Punkt auch dann farbig, wenn AppKit keine Symbolbeschreibung weitergibt.
- EN: SF Symbol colors in the detached bar are now derived from the immediately following metric (`Battery`, `PV`, `Load`, `Grid`, or `Flow`). Solar, home, grid-plug, and flow symbols therefore remain colored even when AppKit does not preserve symbol descriptions.

## 0.3.18 - 2026-07-10

- DE: Sonne, Haus, Akku, Netz und Fluss-Symbol in der abgedockten Leiste sind wieder farbig. Sie verwenden jetzt dieselben festen hellen Semantikfarben wie die zugehoerigen Texte und bleiben dadurch auf dem dunklen Glas-Hintergrund lesbar.
- EN: Solar, home, battery, grid, and flow symbols in the detached bar are colored again. They now use the same fixed bright semantic colors as their associated text, keeping them readable on the dark glass background.
- DE: Fluss-Symbole wechseln weiterhin passend zwischen Gruen beim Laden, Orange beim Entladen, Cyan beim Netzbezug und Violett beim Einspeisen.
- EN: Flow symbols continue to switch appropriately between green for charging, orange for discharging, cyan for grid import, and purple for grid export.

## 0.3.17 - 2026-07-10

- DE: Die abgedockte Leiste verwendet auf ihrem immer dunklen Glas-Hintergrund jetzt feste helle Hochkontrastfarben fuer Akku, Solar, Hauslast, Netzbezug, Einspeisung sowie Laden und Entladen. Ein staerkerer Schatten und eine dunkle Kontur halten die Texte auch ueber dem farbigen Verlauf lesbar.
- EN: The detached slim bar now uses fixed bright high-contrast colors for battery, solar, home load, grid import, grid export, charging, and discharging on its always-dark glass background. A stronger shadow and dark outline keep text readable over the colored gradient.
- DE: Eingefaerbte Symbole werden in der abgedockten Leiste hell dargestellt, damit sie nicht mehr mit dem Hintergrund verschmelzen.
- EN: Colored symbols are rendered bright in the detached bar so they no longer blend into the background.

## 0.3.16 - 2026-07-10

- DE: Die Menueleistenfarben richten sich jetzt nach der tatsaechlich von macOS aufgeloesten Menueleisten-Textfarbe statt nur nach dem allgemeinen Hell-/Dunkelmodus. Dadurch bleiben Akku-, Fluss- und Aktualisierungsfarben auch auf wallpaper-abhaengigen, transparenten und vibrierenden Menueleisten lesbar.
- EN: Menu bar colors now follow the actual menu-bar text color resolved by macOS instead of only the general light/dark mode. Battery, flow, and refresh colors therefore remain readable on wallpaper-dependent, translucent, and vibrant menu bars.

## 0.3.15 - 2026-07-10

- DE: Akku-Symbol und Prozentwert wechseln jetzt unabhaengig von der Energiefluss-Option sichtbar zwischen Rot bis 20 %, Gelb bis 60 % und Gruen ueber 60 %. Dieselben kontrastreichen Stufen gelten im Dashboard auf hellen und dunklen Hintergruenden.
- EN: The battery icon and percentage now visibly switch independently of the energy-flow option between red up to 20%, yellow up to 60%, and green above 60%. The dashboard uses the same high-contrast levels on light and dark backgrounds.
- DE: Ein neu gesetzter Gesamtertrag-Startwert wird exakt uebernommen, ohne das vorherige Messintervall nochmals zu addieren.
- EN: A newly configured total-yield starting value is now adopted exactly without adding the preceding measurement interval again.

## 0.3.14 - 2026-07-10

- DE: Der Gesamtertrag wird jetzt dauerhaft aus allen fortlaufenden Solarmessungen kumuliert und getrennt je Datenquelle gespeichert. Echte Gesamtwerte der Datenquelle bleiben vorrangig; ohne Gesamtwert beginnt die lokale Messung bei 0 kWh und laeuft ueber Tageswechsel und App-Neustarts weiter.
- EN: Total yield is now persistently accumulated from all continuous solar measurements and stored separately per data source. Real totals from the provider remain authoritative; without one, local measurement starts at 0 kWh and continues across day changes and app restarts.
- DE: Aktualisierung, Netzbezug und Hauslast verwenden ein kraeftigeres Royalblau auf hellen und ein helles Cyanblau auf dunklen Hintergruenden.
- EN: Refresh, grid import, and home load now use a stronger royal blue on light backgrounds and a bright cyan blue on dark backgrounds.

## 0.3.13 - 2026-07-10

- DE: Die Farben fuer Aktualisierung, Laden, Entladen, Netzbezug, Einspeisung, Solar und Hauslast sind auf hellen und dunklen Menueleisten deutlich kontrastreicher. Ein adaptiver dezenter Rand verbessert die Lesbarkeit auch auf wechselnden oder transparenten Hintergruenden.
- EN: Refresh, charging, discharging, grid import, grid export, solar, and home-load colors now provide substantially stronger contrast on light and dark menu bars. A subtle adaptive edge improves readability on changing or translucent backgrounds.
- DE: Die Bedeutung bleibt richtungsabhaengig: Laden ist gruen, Entladen orange-rot, Netzbezug blau, Einspeisung violett und Solar goldfarben.
- EN: Colors remain direction-aware: charging is green, discharging orange-red, grid import blue, grid export purple, and solar gold.

## 0.3.12 - 2026-07-10

- DE: Laden, Entladen, Netzbezug und Einspeisung sind in der Menueleiste durch moderne Richtungsbegriffe und Farben sofort erkennbar.
- EN: Battery charging, battery discharging, grid import, and grid export are immediately recognizable in the menu bar through modern direction labels and colors.
- DE: Flussfarben und Richtungsbegriffe bleiben optional; ohne die Flussanzeige erscheinen neutrale Farben und vorzeichenbehaftete Werte.
- EN: Flow colors and direction labels remain optional; disabling the flow display restores neutral colors and signed values.

## 0.3.11 - 2026-07-10

- Made the refresh indicator more obvious by replacing the menu bar values with a blue `Aktualisiert ...` state while data is being fetched.

## 0.3.10 - 2026-07-10

- Added a visible animated refresh indicator in the macOS menu bar while data is being fetched.

## 0.3.9 - 2026-07-10

- Made the dashboard "updated" label count live instead of staying at the value calculated when the menu opened.

## 0.3.8 - 2026-07-10

- Added timeouts for command and URL data sources so a hanging SOLIX request cannot block manual or automatic refresh indefinitely.
- Prevented overlapping refresh runs and made successful refreshes update the visible timestamp to the actual fetch time.

## 0.3.7 - 2026-07-10

- Fixed automatic refresh scheduling by running the macOS refresh timer in common run loop modes, so updates continue reliably while menus or UI tracking are active.

## 0.3.6 - 2026-07-10

- Restored high-contrast bright text in the detached slim bar with a darker glass surface and text shadow.
- Hid `Gesamt`/total yield automatically when the SOLIX data source cannot provide a real cumulative total.

## 0.3.5 - 2026-07-09

- Corrected total-yield handling so a newly entered Anker app cumulative value resets the local runtime counter instead of leaving `Gesamt` at today's value.
- Ignored zero-valued API totals when choosing a total-yield source and added an extra SOLIX statistics lookup.
- `Gesamt` now stays empty instead of showing the local daily/runtime counter when neither the API nor the configured Anker app start value provides a true cumulative total.
- Improved readability of default text in the detached slim bar on bright/glass backgrounds.
- Rounded the app icon shown in the menu bar and detached slim bar.

## 0.3.4 - 2026-07-09

- Replaced the app icon with the approved brighter modern SolixBar icon.
- Updated the bundled macOS `.icns`, in-app PNG icon, and project homepage icon.

## 0.3.3 - 2026-07-09

- Added a one-time menu bar migration so Netzbezug/grid import appears in the selected menu bar values.
- Improved menu bar text contrast, especially for PV values on light menu bars.
- Fixed compact history graph spacing so labels, axes, and lines no longer overlap.
- Centered custom day input values horizontally and vertically in dashboard and detached history windows.
- Added more detailed log entries for user actions, graph changes, detached views, settings preview/save/reset, and manual refresh.

## 0.3.2 - 2026-07-09

- Added a local Gesamtertrag/total-yield start value for SOLIX live mode when Anker does not expose the cumulative app value through the API.
- SolixBar now continues counting total yield from the entered Anker app value instead of showing only the local runtime counter.

## 0.3.1 - 2026-07-09

- Renamed the home metric from Haus/Hausverbrauch to Hauslast.
- Corrected Solarbank 4 home-load mapping to prefer real smart-meter home load over Solarbank output power.
- Corrected grid mapping so export is shown as a negative grid value instead of zero.
- Added an optional local correction field for today's yield when Anker reports 0 kWh for the day.
- Reduced tooltip delay for help question marks to about 0.1 seconds.

## 0.3.0 - 2026-07-09

- Removed the desktop widget from the app and project homepage.
- Added visible question-mark help controls next to settings, with short explanations on hover.
- Added a setting to lock or unlock the detached slim menu bar so it cannot be moved accidentally.
- Added app appearance settings for automatic system mode, light mode, and dark mode.
- Added an app language setting for German or English visible UI text.
- Changed the detached slim menu bar menu action so it switches between detach and dock.
- Forced the app icon to appear in the macOS menu bar while the slim bar is detached, even when the icon is normally hidden.

## 0.2.0 - 2026-07-09

- Updated the project homepage with a new rendered screenshot of the detached slim menu bar.
- Bumped the app to the 0.2 series after the larger detached-bar, widget-resize, graph, logging, and homepage updates.

## 0.1.22 - 2026-07-09

- Moved the detached slim menu bar to desktop-accessory level so normal app windows always appear in front of it.

## 0.1.21 - 2026-07-09

- Added fullscreen-space detection for the detached slim menu bar: it remains available on normal desktops but hides automatically on fullscreen app spaces.
- Restored the detached slim menu bar automatically when returning from a fullscreen space to a normal desktop.

## 0.1.20 - 2026-07-09

- Kept the detached slim menu bar at normal window level while making it visible on all macOS desktops again.

## 0.1.19 - 2026-07-09

- Changed the detached slim menu bar from a floating panel to a normal borderless window so other windows can move in front of it.
- Removed the always-on-top behavior from the detached slim bar while keeping its saved position and custom appearance.

## 0.1.18 - 2026-07-09

- Added reliable edge-drag resizing to the desktop widget so width and height can be changed directly at the window border.
- Improved the history graph with a modern gradient background, clearer plot area, stronger line colors, soft line shadows, and subtle area fills.
- Saved the detached slim menu-bar position and restored it after app restart.
- Changed the detached slim bar behavior so it no longer stays above fullscreen apps.

## 0.1.17 - 2026-07-09

- Added a local app log file at `~/Library/Application Support/SolixBar/SolixBar.log` plus a menu action to reveal it.
- Restored the detached slim menu bar automatically after app restart when it was active before quitting.
- Refined the detached slim bar with a more colorful but readable accent gradient based on the selected metrics.
- Strengthened energy-flow colors for solar production, battery storage, and consumption.

## 0.1.16 - 2026-07-09

- Improved the detached slim bar background with a more readable modern macOS-style surface.
- Removed the duplicated Online/Offline label from the detached slim bar.
- The macOS menu bar now shows Online/Offline with a colored status dot while the slim bar is detached.
- Added a separate scaling control for the detached slim bar.

## 0.1.15 - 2026-07-09

- Fixed the detachable slim menu-bar window so it uses the same symbols, arrows, colors, order, and selected values as the real macOS menu bar.
- The detached slim bar now resizes automatically based on the number of visible values.
- While the slim bar is detached, the macOS menu bar keeps only an Online/Offline status label and restores the full value display when the slim bar is closed.
- Added a glass-style background to the detached slim bar.

## 0.1.14 - 2026-07-09

- Added a detachable slim menu-bar window that mirrors the selected menu-bar values below the macOS menu bar.
- The detached slim bar stays independent from the large dashboard and can be closed with its inline close button.
- While the slim bar is detached, the full value text is removed from the macOS menu bar and restored when the slim bar is closed.

## 0.1.13 - 2026-07-09

- Added visible app version information in the settings window and menu.
- Added a detachable dashboard window that opens below the macOS menu bar.
- Removed the custom desktop-widget resize overlay so macOS native window resizing can work without intercepted mouse events.
- Fixed Solarbank 4 battery-flow mapping by using the signed charging power field.
- Added local fallback energy counting for today's and total solar yield when the Anker API reports `0.00`.
- Improved menu bar energy-flow arrows with higher-contrast green/red glyphs instead of low-contrast yellow arrows.
- Reduced overlap risk in compact history graph layouts.

## 0.1.12 - 2026-07-07

- Removed all desktop-widget scale buttons and the widget-size slider.
- Simplified desktop-widget resizing so the window is resized by dragging the edge or corner.
- Updated the project site to use rendered PNG screenshots, including a new desktop-widget image.

## 0.1.11 - 2026-07-07

- Fixed data-source settings so Demo, local JSON command, and JSON URL can be selected again without SOLIX login fields forcing the local helper mode.
- Data-source settings now only show the fields relevant to the selected mode.
- Improved desktop widget resizing with native resize support, wider visible resize handles, and a direct widget-size slider.
- Kept today energy visible by falling back to `0.00 kWh` while Anker has not yet reported a daily energy total.
- Updated the GitHub Pages site to describe the corrected live setup and widget behavior.

## 0.1.10 - 2026-07-07

- Fixed live SOLIX mapping for Solarbank 4 systems so the app receives real battery, solar, home load, grid, and battery-flow values instead of empty `null` fields.
- Added a guarded today-energy lookup for the live SOLIX helper.

## 0.1.9 - 2026-07-07

- Added SOLIX login fields for email, password, and country directly to the data source settings.
- Saving SOLIX login fields now writes the local ignored `work/solixbar.env` file automatically.
- Saving SOLIX login fields also switches the app to the prepared local JSON helper command.

## 0.1.8 - 2026-07-07

- Added explicit plus and minus controls inside the desktop widget for reliable scaling.
- Clarified the energy-flow settings: the energy-flow field is separate from the option that shows colored direction arrows.
- Moved graph legend labels below the title to avoid overlap with the selected time range.
- Increased x-axis tick density for 24-hour, 7-day, 30-day, and custom graph ranges.

## 0.1.7 - 2026-07-07

- Replaced the app icon with the new energy-flow battery design.
- Switched menu bar energy-flow indicators to clear text arrows that change direction by import, export, charging, and discharging.
- Added visible right, bottom, and corner resize grips to the desktop widget.
- Added colored label backgrounds to the graph legend.

## 0.1.6 - 2026-07-07

- Made graph x-axis labels explicitly depend on the selected range.
- 24-hour ranges now show time labels, while 7-day and longer ranges show date-based labels.
- Kept grid and x-axis labels visible even when there are not yet enough samples for a line.

## 0.1.5 - 2026-07-07

- Fixed desktop widget resizing by preserving the current window frame during refreshes.
- Increased the default widget height for a longer graph area.
- Added resize behavior to the right edge, bottom edge, and bottom-right handle.

## 0.1.4 - 2026-07-07

- Added an optional menu bar energy-flow field with colored up/down arrows for solar, battery, and grid flow.
- Colored energy-flow values from green through yellow to red depending on storage/export versus consumption/import.
- Improved graph time axes so 24h, 7-day, 30-day, and custom ranges show matching x-axis ticks.
- Added a visible resize handle and stronger size persistence to the floating desktop widget.
- Updated the GitHub homepage screenshots and feature text for the new flow and graph behavior.

## 0.1.3 - 2026-07-07

- Hid unused command or URL fields in the data source settings depending on the selected mode.
- Made the desktop widget resizable.
- Added minimum sizing to the detached graph window for safer resizing.

## 0.1.2 - 2026-07-07

- Added graph controls to show or hide battery, solar, and grid import lines.
- Added the same graph controls to the detached large graph window.
- Added optional colored energy-flow arrows for the menu bar.
- Cleared stale demo values when switching to an unconfigured live data source.
- Strengthened metric panel background colors while keeping each metric's color identity.
- Changed grid import icon color to blue/teal for clearer distinction.

## 0.1.1 - 2026-07-07

- Added clearer screenshots to the GitHub homepage and README.
- Improved tooltip texts with short explanations for each field.
- Reworded metric tooltips so they explain what each field means.
- Added total yield as a dashboard, widget, and menu bar metric.
- Lightened metric panel backgrounds and made panel animation more subtle.
- Raised graph power scale to at least 2000 W.
- Added subtle graph line animation.
- Added soft animated backgrounds to dashboard and widget metric panels.

## 0.1.0 - 2026-07-07

Initial local release of SolixBar.

- Native macOS menu bar app for Anker SOLIX overview data.
- Demo mode, local JSON command mode, and JSON URL mode.
- Configurable menu bar metrics, labels, symbols, icon visibility, and scaling.
- Login autostart support.
- Modern dropdown dashboard with battery, solar, home consumption, grid import, battery flow, daily yield, and status.
- History graph with battery, solar, and grid import lines.
- Time ranges: current, 24 hours, 7 days, 30 days, and custom.
- Enlarged graph window.
- Floating desktop widget window.
- Short tooltips for settings, metric cards, graph controls, and widget fields.
- App icon and packaged macOS app bundle script.
