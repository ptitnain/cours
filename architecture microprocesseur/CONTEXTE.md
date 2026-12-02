# Architecture d'un système à microprocesseur (SYS3041), 3A S1

- **Enseignante** : Chiraz TRABELSI. Coefficient 3.
- **Thèmes** : représentation des données et arithmétique, architecture d'un microprocesseur, programmation bas niveau en assembleur (ARM Cortex-M0+), microcontrôleurs (carte STM32L053).

## Supports
- `Cours/`
  - **Cours 1** : représentation des nombres (binaire, hexa, complément à 2, virgule flottante IEEE 754).
  - **Cours 2** : architecture d'un ordinateur et d'un microprocesseur (CPU, UAL, registres, bus, RAM/ROM, E/S).
  - **Cours 3** : jeu d'instructions, RISC vs CISC, pipeline, aléas et parallélisme.
  - **Cours 5** : interfaçage avec la mémoire et les E/S (types de mémoires, décodage d'adresses).
  - **Cours 6** : programmation assembleur ARM Cortex-M0+ (registres, load/store, branchements).
- `TD/` : TD1 représentation des données, TD2 pipeline (5 étages LI/DI/LR/EX/ER), TD3 mémoire et bus.
- `TP/` : TP0 installation de STM32CubeIDE (sous Windows) et prise en main ; **TP1** assembleur, débogage et fonctions ; **TP2** assembleur, tableaux et GPIO (ajoutés le 02/12/2026).
- `Datasheets/` : manuel de programmation Cortex-M0+ (PM0223) et manuel de référence STM32L053 (1000+ pages, à consulter au besoin).

Il manque un « cours 4 » sur Moodle à cette date.

## Restés sur Moodle
Compilateur C en ligne, convertisseur virgule flottante.

## Liens avec les autres matières
Représentation binaire/hexa : voir aussi `PASS remise à niveau/électronique` (TD numération, code de Gray). Les cartes STM32 reviennent en **traitement du signal** (STM32H750B-DK).
