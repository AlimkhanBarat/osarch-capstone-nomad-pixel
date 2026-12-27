# Hardware standard: Nomad Pixel Games

What the company buys, for which role, and why. Prices are in KZT from online shops in
Kazakhstan, checked on 27 December 2026. Prices change, so check them again before buying.

## Price list

| Item | For | Model | Qty | Price | Total | Vendor | Date |
|---|---|---|---|---|---|---|---|
| Game PC | 5 programmers, 4 artists, 2 testers | Intel Core i7-14700F, 32 GB DDR5, 1 TB SSD, RTX 4060 8 GB | 11 | 743 700 | 8 180 700 | [q7c.kz (QSC)](https://q7c.kz/p125819606-igrovoj-kompyuter-intel.html) | 27.12.2026 |
| Office PC | producer | Intel Core i5-14400, 16 GB DDR4, 512 GB SSD | 1 | 223 887 | 223 887 | [q7c.kz (QSC)](https://q7c.kz/p125168842-kompyuter-core-14400.html) | 27.12.2026 |
| Windows 11 Pro licence | every PC | OEM 64-bit (FQC-10548), to order | 12 | 97 890 | 1 174 680 | [1.kz](https://1.kz/programmnoe-obespechenie/11-pro-64bit-oei-rus/) | 27.12.2026 |
| Server | file server | Dell PowerEdge T150 (210-BBSX): Xeon E-2324G, 16 GB, 1 TB HDD, out of stock on this date | 1 | 599 950 | 599 950 | [AplTech](https://www.apltech.kz/tovar/243462/dell-poweredge-t150-server-210-bbsx) | 27.12.2026 |
| System disk | server, Ubuntu | Kingston A400 480 GB SSD | 1 | 48 990 | 48 990 | [Technodom](https://www.technodom.kz/p/vnutrennij-ssd-gb-kingston-a-sata-iii-57712) | 27.12.2026 |
| Data disk | /srv/assets | Seagate IronWolf 4 TB (ST4000VN006) | 1 | 129 521 | 129 521 | [AplTech](https://www.apltech.kz/tovar/226674/seagate-hdd-nas-ironwolf-st4000vn006) | 27.12.2026 |
| Backup disk | /srv/backup | Seagate IronWolf 8 TB (ST8000VN004) | 1 | 217 090 | 217 090 | [TechPlaza](https://techplaza.kz/seagate-ironwolf-8tb-st8000vn004/) | 27.12.2026 |
| External USB disk | weekly copy, kept outside the office | Seagate Expansion Portable 4 TB (STKM4000400) | 1 | 98 935 | 98 935 | [DirectShop](https://directshop.kz/products/seagate-expansion-stkm4000400) | 27.12.2026 |
| UPS | server and switch | APC Back-UPS 1600VA (BX1600MI-GR) | 1 | 111 020 | 111 020 | [wifi.kz](https://wifi.kz/catalog/ibp-ups/istochnik-bespereboynogo-pitaniya-apc-back-ups-1600va-230v-avr-schuko-sockets/) | 27.12.2026 |
| Network switch | office network | TP-Link TL-SG1024D, 24 gigabit ports | 1 | 52 020 | 52 020 | [Satu.kz](https://satu.kz/p1513326-link-sg1024d-kommutator.html) | 27.12.2026 |

| Part | Total, KZT |
|---|---|
| 12 workstations with Windows licences | 9 579 267 |
| Server, disks, UPS, switch | 1 257 526 |
| **Everything new** | **10 836 793** |

Not included: monitors, keyboards, mice, network cables, delivery and installation. We assume
the studio already has monitors and keyboards.

10 836 793 KZT is the price if every machine is bought new. An existing PC that meets the
standard can stay, and the studio buys only what is missing.

## Why, by role

**Programmers, artists, testers: one Game PC.** Artists work with large textures and 3D
models, programmers build the game, testers run it. All three need a graphics card and
32 GB of RAM. One model for 11 people is easier to set up, repair and replace.

**Producer: Office PC.** Documents, mail, planning and copying the weekly backup do not need
a graphics card. Price difference: 519 813 KZT.

**Windows 11 Pro.** The sellers do not show a Windows Pro licence with the PCs, so we count
one for each. Pro has local group policy, BitLocker and Remote Desktop, which Home does not
fully offer. We do not use the very cheap keys sold on marketplaces, because we cannot prove
that they are legal.

**Server.** A tower server with ECC memory (ask the seller to confirm it) and four 3.5" bays: enough for the system, data
and backup disks, with one bay free. It runs Ubuntu Server, so no server licence is needed.
The server was out of stock, so confirm the delivery date before ordering. The 2.5" SSD needs a 3.5" adapter; check that the seller includes one.

**Disks.** Separate disks for the system, data and backup (see decisions 2 and 3). The limit
of the backup size is explained in decision 7.

**UPS.** A power cut during a write can damage files. The UPS gives time to shut the server
down. Automatic shutdown over USB is not configured yet.

**Switch.** All 12 PCs and the server need wired gigabit ports; 24 ports leave room to grow.

## When to replace

- PCs: review after 4 years.
- Server disks: replace when SMART shows errors, or after 5 years.
- UPS battery: test once a year.

## Lab and real hardware

The lab uses two virtual machines on a laptop. Their specifications are in
[inventory.csv](../evidence/inventory.csv). This document describes what the client would buy.
