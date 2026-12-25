export const CRON_PRESETS = [
  { label: "Every 5 minutes", value: "*/5 * * * *" },
  { label: "Every 15 minutes", value: "*/15 * * * *" },
  { label: "Every 30 minutes", value: "*/30 * * * *" },
  { label: "Every hour", value: "0 * * * *" },
  { label: "Every 6 hours", value: "0 */6 * * *" },
  { label: "Daily at 06:00", value: "0 6 * * *" },
  { label: "Daily at 06:00, 10:00, 12:00", value: "0 6,10,12 * * *" },
  { label: "Daily at 6:05, 10:05, 18:05", value: "5 6,10,18 * * *" },
  { label: "Daily at 10:05, 18:05", value: "5 10,18 * * *" },
  { label: "Daily at 22:00", value: "0 22 * * *" },
]