import type { RecallRecord } from "./matcher";

type FDARow = {
  recall_number?: string;
  recalling_firm?: string;
  product_description?: string;
  reason_for_recall?: string;
  report_date?: string;
  classification?: string;
  code_info?: string;
  distribution_pattern?: string;
  status?: string;
};

export async function fetchRecentFoodRecalls(limit: number): Promise<RecallRecord[]> {
  const url = `https://api.fda.gov/food/enforcement.json?limit=${limit}&sort=report_date:desc`;
  const res = await fetch(url);
  if (!res.ok) {
    throw new Error(`FDA request failed: ${res.status}`);
  }
  const json = (await res.json()) as { results?: FDARow[] };
  return (json.results ?? []).map((row) => ({
    id: row.recall_number ?? crypto.randomUUID(),
    recallingFirm: row.recalling_firm,
    productDescription: row.product_description,
    reasonForRecall: row.reason_for_recall,
    reportDate: row.report_date,
  }));
}