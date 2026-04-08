# LoanEngine 1.0

# Overblik

LoanEngine er et mindre COBOL-baseret beregningsprojekt, der kører på en z/OS mainframe og er integreret med en moderne webapplikation bygget i Node.js via Zowe / ZOAU.

Projektet demonstrerer, hvordan klassiske mainframe-teknologier kan integreres med moderne webapplikationer til beregning af lånedata og amortisationstabeller.

---

# Funktionalitet

Programmet modtager lånedata fra en webapplikation og:

- Beregner amortisationsdata for forskellige lånetyper:
  - Annuitetslån
  - Serielån
  - Stående lån
- Returnerer beregningsresultater til webserveren
- Data videresendes til frontend, hvor amortisationstabeller visualiseres

---

# Arkitektur

Flowet i systemet er som følger:

1. Frontend (viser amortisationstabeller og modtager brugerinput)
2. Node.js webserver
   - Modtager brugerinput fra frontenden
   - Sender data til mainframe via Zowe/ZOAU
3. COBOL-program på z/OS
   - Udfører låneberegninger
   - Returnerer resultater
4. Response flow tilbage til frontend

---

# Integration

Projektet består af flere teknologier, der arbejder sammen på tværs af moderne og legacy systemer:

- Node.js (JavaScript)
  - Modtager input fra frontend
  - Håndterer kald til mainframe

- Zowe CLI / Zowe API
  - Bruges som bro mellem webapplikationen og z/OS

- ZOAU (Z Open Automation Utilities)
  - Muliggør dataudveksling mellem Node.js og COBOL-programmet på z/OS

- COBOL (z/OS Mainframe)
  - Udfører beregning af amortisationsdata
  - Returnerer resultater til webserveren

---

# Formål

Formålet med projektet er at:

- Demonstrere integration mellem mainframe og moderne webteknologi
- Arbejde med COBOL i en praktisk anvendelse
- Implementere basale lånemodeller i COBOL kode.

---

# Læringsmål

Gennem projektet har jeg arbejdet med:

- COBOL på z/OS
- Mainframe-integration via Zowe og ZOAU
- Dataudveksling mellem backend og frontend systemer
- Implementering af lånemodeller.

---

# Status

Projektet er stadig under udvikling og bruges primært til min egen læring.

---

# Kørsel

Selve webserveren kan køres blot ved at Node.js er installeret på computeren. Dog kræver det at webserveren køres på en bestemt IBM webserver som jeg har personlig adgang til via Z Xplore platformen, for at ZOAU virker.

# Forfatter

Udviklet af André Gertsen
