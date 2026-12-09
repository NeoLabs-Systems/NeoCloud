package assistant

import "github.com/NeoLabs-Systems/neolabs-go/agent/host"

// Tools write their fixed labels in English; neolabs-go's host.Catalog
// translates them on the way to the client. What the model writes and the
// person's own data (file names, paths) are never translated.

// catalogs holds every language besides English.
var catalogs = map[string]*host.Catalog{"de": host.NewCatalog(german)}

// german is the German catalog for the tools' fixed labels. A label missing
// here shows in English, so add new tool labels here too (a test checks).
var german = map[string]string{
	// Values
	"yes": "ja", "no": "nein", "never": "nie", "expired": "abgelaufen",
	"folder": "Ordner", "file": "Datei", "no limit": "unbegrenzt",
	"view": "ansehen", "view and upload": "ansehen und hochladen", "upload only": "nur hochladen",
	"from Trash": "aus dem Papierkorb", "in {n} days": "in {n} Tagen", "in 1 day": "in 1 Tag",

	// Step labels
	"Looking it up":            "In der Hilfe nachsehen",
	"Opening a folder":         "Ordner öffnen",
	"Searching your files":     "Dateien durchsuchen",
	"Reading the details":      "Details lesen",
	"Checking your storage":    "Speicher prüfen",
	"Creating a folder":        "Ordner erstellen",
	"Renaming":                 "Umbenennen",
	"Moving":                   "Verschieben",
	"Moving to trash":          "In den Papierkorb legen",
	"Reading your share links": "Freigabelinks lesen",
	"Creating a share link":    "Freigabelink erstellen",
	"Turning off a link":       "Link deaktivieren",
	"Checking Review":          "Prüfen ansehen",
	"Asking AI to organise":    "KI ordnen lassen",

	// Step summaries
	"1 topic": "1 Thema", "{n} topics": "{n} Themen", "Nothing found": "Nichts gefunden", "Empty": "Leer",
	"1 item": "1 Element", "{n} items": "{n} Elemente", "1 result": "1 Treffer", "{n} results": "{n} Treffer",
	"{} used": "{} belegt", "Created {}": "{} erstellt", "Renamed to {}": "In {} umbenannt", "Moved {}": "{} verschoben",
	"Trashed {}": "{} im Papierkorb", "No links": "Keine Links", "1 link": "1 Link", "{n} links": "{n} Links",
	"Shared {}": "{} freigegeben", "Turned off the link to {}": "Link zu {} deaktiviert",
	"1 suggestion": "1 Vorschlag", "{n} suggestions": "{n} Vorschläge",
	"1 file queued": "1 Datei eingereiht", "{n} files queued": "{n} Dateien eingereiht",

	// Approval cards
	"Create folder {}":        "Ordner {} erstellen",
	"Rename {}":               "{} umbenennen",
	"Move {}":                 "{} verschieben",
	"Move {} to trash":        "{} in den Papierkorb legen",
	"Share {} with a link":    "{} per Link teilen",
	"Turn off the link to {}": "Link zu {} deaktivieren",
	"Organise {} with AI":     "{} mit KI ordnen",
	"In":                      "In", "New name": "Neuer Name", "To": "Nach", "Restore": "Wiederherstellen",
	"Expires": "Läuft ab", "Visitors can": "Besucher können", "Suggestions go to": "Vorschläge landen in",

	// Tables, cards and links
	"Found": "Gefunden", "Name": "Name", "Kind": "Art", "Size": "Größe", "Modified": "Geändert", "Created": "Erstellt",
	"Folder": "Ordner", "Item": "Element", "Downloads": "Downloads", "Shared": "Geteilt", "Tags": "Tags",
	"Share links": "Freigabelinks", "Largest files": "Größte Dateien", "By type": "Nach Art",
	"Storage": "Speicher", "Used": "Belegt", "of {}": "von {}", "Trash": "Papierkorb", "Old versions": "Alte Versionen",
	"Review": "Prüfen", "Waiting": "Offen", "Confident": "Sicher", "Rule ideas": "Regelideen",
	"Open Trash": "Papierkorb öffnen", "Open Review": "Prüfen öffnen", "Files": "Dateien",
	"Link to {}": "Link zu {}",
	"Anyone with this link can open it. You find it again under Share.": "Alle mit diesem Link können es öffnen. Du findest ihn wieder unter Teilen.",

	// Naming, tagging and sorting with AI; cleanup
	"Asking AI for suggestions": "KI um Vorschläge bitten", "Reading suggestions": "Vorschläge lesen",
	"Deciding suggestions": "Über Vorschläge entscheiden", "Applying a suggestion": "Vorschlag übernehmen",
	"Looking for clutter": "Nach Überflüssigem suchen", "Removing empty folders": "Leere Ordner entfernen",
	"Apply {}": "{} übernehmen", "Decline {}": "{} ablehnen", "Tag {}": "{} verschlagworten",
	"Applied {}": "{} übernommen", "Declined {}": "{} abgelehnt", "Updated {}": "{} aktualisiert", "Removed {}": "{} entfernt",
	"1 empty folder": "1 leerer Ordner", "{n} empty folders": "{n} leere Ordner", "1 folder": "1 Ordner", "{n} folders": "{n} Ordner",
	"1 file": "1 Datei", "{n} files": "{n} Dateien",
	"Change": "Änderung", "Folders": "Ordner", "New folder": "Neuer Ordner",
	"Suggestions": "Vorschläge", "Waiting in Review": "Wartet in Prüfen", "File": "Datei", "Suggested": "Vorschlag", "Sure": "Sicher",
	"Cleanup": "Aufräumen", "Duplicate groups": "Duplikatgruppen", "Empty folders": "Leere Ordner", "Duplicates": "Duplikate",

	// Sharing with people
	"Reading who has access": "Zugriff lesen", "Inviting someone": "Jemanden einladen", "Removing access": "Zugriff entfernen",
	"Share {} with {}": "{} mit {} teilen", "Stop sharing {} with {}": "{} nicht mehr mit {} teilen",
	"Shared {} with {}": "{} mit {} geteilt", "Stopped sharing with {}": "Nicht mehr mit {} geteilt",
	"1 person": "1 Person", "{n} people": "{n} Personen", "1 day": "1 Tag", "{n} days": "{n} Tage",
	"With": "Mit", "can view": "kann ansehen", "can edit": "kann bearbeiten",
	"Shared with": "Geteilt mit", "Person": "Person", "Access": "Zugriff",

	// Signing
	"Reading signature requests": "Signaturanfragen lesen", "Preparing a signature request": "Signaturanfrage vorbereiten",
	"Sending for signing":    "Zur Unterschrift senden",
	"Prepare {} for signing": "{} zur Unterschrift vorbereiten", "Send {} for signing": "{} zur Unterschrift senden",
	"Sent {}": "{} gesendet", "Draft made": "Entwurf erstellt", "{} found": "{} gefunden",
	"1 field": "1 Feld", "{n} fields": "{n} Felder", "1 request": "1 Anfrage", "{n} requests": "{n} Anfragen",
	"Signers": "Unterzeichnende", "Fields": "Felder", "Message": "Nachricht", "found automatically": "automatisch erkannt",
	"Signature requests": "Signaturanfragen", "Title": "Titel", "Status": "Status", "Updated": "Aktualisiert",
	"Signatures": "Unterschriften", "Initials": "Initialen", "Dates": "Daten", "Names": "Namen", "Places": "Orte",
	"Checkboxes": "Kästchen", "Other fields": "Weitere Felder",
	"Open Signatures": "Signaturen öffnen", "Open the draft": "Entwurf öffnen",
	"draft": "Entwurf", "sent": "gesendet", "being signed": "wird unterschrieben", "finishing": "wird abgeschlossen",
	"signed": "unterschrieben", "cancelled": "abgebrochen", "declined": "abgelehnt",
}
