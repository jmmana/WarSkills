# Example: a duplicate caught before it was written

## Request

> Add a helper that turns a date into "18 Dec 2026" for the invoice page.

## Step 1: name the need

`format date` (verb + object).

## Step 2: search

```
$ scripts/find-similar.sh "format date" src/
src/lib/format-date.ts:2 formatDate 100
src/billing/format-invoice-date.ts:4 formatInvoiceDate 67
src/lib/format-text.ts:2 formatText 50
```

(Output is illustrative.)

Two hits are real: `formatDate` formats ISO text, and `formatInvoiceDate` was written by another team for a similar job.

## Step 3: decide

- `formatDate` almost fits: it has no locale or style option. Extend it.
- `formatInvoiceDate` is a duplicate of the new need. Do not write a third.

Extension, backwards compatible:

```ts
/** Formats a date as ISO text, or as a short readable date with { style: 'short' }. */
export function formatDate(value: Date, options: { style?: 'iso' | 'short' } = {}): string {
  const { style = 'iso' } = options;
  return style === 'short' ? shortFormatter.format(value) : value.toISOString();
}
```

Existing callers pass one argument and still get ISO text.

## Step 4: document and clean up

```
$ scripts/build-catalog.sh src/ --out CATALOG.md
```

In the same pull request: point `formatInvoiceDate` callers at `formatDate(value, { style: 'short' })`, mark `formatInvoiceDate` deprecated if it is public, and regenerate the catalog.

## Result

No new function. One option added, one duplicate retired, the catalog updated.
