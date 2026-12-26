# Backups

`modules.nixos.backups` supplies defaults for each job in `services.restic.backups`. Callers supply the repository, paths, and credential files.

| Setting | Overridable default |
| --- | --- |
| Schedule | 03:00 plus up to one hour of random delay |
| Missed runs | Catch up automatically |
| During a backup | Prevent sleep and initialize missing repositories |
| Retention | 14 daily, 8 weekly, 12 monthly and 3 yearly snapshots |
