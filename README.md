# MDO DC-10-30 wing – AE4205 Group 9

Wing (planform + CST airfoil) and cruise condition optimisation of the DC-10-30 for minimum CO2,
MDF architecture with a Gauss–Seidel MDA (Loads → Structures → Aerodynamics → Performance).

Team 9: Helena Torreño, Martijn Kochuijt

## Set-up (Windows only – Q3D's VGK solver does not run on Mac/Linux)
1. Clone the repo.
2. Check that the tools are in the root folder, unchanged:
   `Q3D_solver.p`, `Storage/` (avl, xfoil, vgk, vgkcon .exe), `matlab-jsystem-master/`, `EMWET.p`.
3. Open MATLAB **in this folder** (both tools use relative paths) and run `main.m`.

## Layout
| Folder | What |
|---|---|
| root | `main.m`, Q3D and EMWET (unchanged) |
| `src/` | one function per XDSM block + helpers (`D_airfoil2.m` from Tutorial 2) |
| `post/` | tables and plots for the Part 2 report |
| `tests/` | stand-alone checks, run in order 01 → 05 before the first fmincon run |
| `data/` | initial airfoil coordinates |
| `results/` | `history.mat`, `final.mat`, figures (`results/scratch/` is not tracked) |

## XDSM → code
| Step | Block | File |
|---|---|---|
| 0, 11→1 | Optimizer | `main.m` (fmincon) |
| 1, 6→2 | MDA (Gauss–Seidel) | `src/mda.m` |
| 2 | Loads (Q3D inviscid, n_max·MTOW, M_MO) | `src/loads.m` |
| 3 | Structures (EMWET) | `src/structures.m` |
| 4 | Aerodynamics (Q3D viscous, cruise) | `src/aerodynamics.m` |
| 5 | Performance (Breguet) | `src/performance.m` |
| 7–9 | Constraints g1–g3 | `src/evalDesign.m` → `src/conFun.m` |
| 10 | Objective f | `src/evalDesign.m` → `src/objFun.m` |

## Working together
- `git pull` before you start, commit small and often, `git push` when something works.
- Agree who owns which file; don't edit the same file at the same time.
- Never commit with a broken `main.m`; test new code in `tests/` first.
