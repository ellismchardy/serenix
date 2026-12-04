# 0010 — Sleep stages behind an accuracy bar

**Date:** 2026-12-04
**Status:** accepted

Sleep stages (Light, Deep, REM) move out of "Not in v1", gated behind a measurable PSG accuracy bar
in the sleep accuracy harness rather than shipped on faith. Below the bar, Serenix stays on
sleep/wake (Sleep Period, Time Asleep, Wake Bouts) instead of showing weak estimates or falling back
to 3-class (Wake, NREM, REM).

## The bar
Evaluated on **held-out / unseen Reference Nights** (never training nights) at 30-second Epochs:
- **Primary gate (Wearanize+):** 4-class pooled Cohen's κ **≥ 0.45** (matching WHOOP's published
  0.44–0.48 band against PSG), with per-stage recall **≥ 0.40** for each of Light, Deep and REM so
  a model cannot hit the κ floor by ignoring Deep.
- **Secondary sanity floor (DREAMT):** 4-class pooled κ **≥ 0.35**, confirming the model does not
  collapse on disrupted sleep-clinic nights.
- **Owner EEG headband nights:** optional sanity check, never a hard gate.

## Constraints
- **Pure Swift on device (`SerenixCore`, ADR 0001, ADR 0002):** exported model weights/trees over
  per-epoch RR, HR, motion and time-of-night features — no Core ML, no backend.
- **Subordinate to sleep/wake (#85):** staging only subdivides Time Asleep inside a Sleep Period
  (`Light + Deep + REM == Time Asleep`) and never alters Sleep Onset, Final Wake or Wake Bouts.
  Optional and all-or-nothing per Night; never computed for Naps.
- **Training-data licences (#80):** weights shipped in Serenix must be trained on open-licence
  datasets (e.g. Challenge 2018, HMC, Walch) unless the Wearanize+ or DREAMT owners grant written
  permission.

## Considered options
- **Keep sleep stages out of v1 indefinitely:** leaves a core expectation of wearable sleep tracking
  unaddressed even though the Strap provides RR intervals alongside HR and motion.
- **Ship 3-class (Wake, NREM, REM) if Deep misses the bar:** introduces clinical "NREM" wording
  most users don't recognise and complicates Apple Health export for marginal gain.
- **Require κ ≥ 0.50:** approaches the ceiling of wrist HRV + motion literature without raw PPG and
  risks blocking a useful, WHOOP-parity pure-Swift model.
