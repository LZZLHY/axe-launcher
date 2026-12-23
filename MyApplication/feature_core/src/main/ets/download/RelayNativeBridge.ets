export interface RelayStatsNative {
  requests: number;
  failures: number;
  fallbacks: number;
  authRejects: number;
  tripped: boolean;
  usable: boolean;
}
