# SysPet

## Shared Data Contract
All services share the `./data` volume:
- `data/history.csv` — Appended every 5s: `timestamp,cpu_pct,mem_pct,disk_free_gb,load_1m,temp_c,net_rx_kb,zombie_procs,mood`
- `data/alerts.log` — Appended on threshold breach: `[YYYY-MM-DD HH:MM:SS] [MOOD] message`
