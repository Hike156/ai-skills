# Safe Fallback Patterns

When under time pressure and a full fix isn't ready yet, degrade safely
rather than crash or silently proceed with bad data:

```typescript
// Safe default + warning instead of crashing
function getConfig(key: string): string {
  const value = process.env[key];
  if (!value) {
    console.warn(`Missing config: ${key}, using default`);
    return DEFAULTS[key] ?? '';
  }
  return value;
}

// Graceful degradation instead of a broken feature
function renderChart(data: ChartData[]) {
  if (data.length === 0) return <EmptyState message="No data available" />;
  try {
    return <Chart data={data} />;
  } catch (error) {
    console.error('Chart render failed:', error);
    return <ErrorState message="Unable to display chart" />;
  }
}
```

This is a stopgap, not a substitute for Phase 1-4 — file it as a known gap
and schedule the real root-cause fix.
