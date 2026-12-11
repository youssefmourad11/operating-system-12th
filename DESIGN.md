# SysPet Design Document

## Creature Identity
- **Creature Name:** [Team Creature Name]
- **Personality & Habit:** [How it talks and one habit]
- **7 Mood Faces:**
  - Happy: `(^_^)`
  - Tired: `(-_-)z`
  - Hungry: `(o_0)~`
  - Feverish: `(>_<)`
  - Scared: `(0_0)!`
  - Worried: `(._.)?`
  - Sleeping: `(u_u)`

## Design Choices
- **A. Log Format:** CSV with header (`timestamp,cpu_pct,mem_pct,disk_free_gb,load_1m,temp_c,net_rx_kb,zombie_procs,mood`)
- **B. Thresholds:**
  - Tired: CPU >= 70%
  - Hungry: Free Disk <= 5 GB
  - Feverish: Temp >= 75°C or Zombie Processes > 2 (VM fallback)
  - Sleeping: CPU < 5% for 3+ minutes (36 consecutive samples)
- **C. Extra Metric:** Zombie processes (`Z` state count in `ps`)
- **D. Report Style:** Styled HTML report of the last 1 hour with summary table and chart
