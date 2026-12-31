/** Empties the trash, at most 500 files a time. Returns how many went. */
export async function tidy(url: string, service: string, http: typeof fetch = fetch): Promise<number> {
  const headers = { apikey: service, Authorization: `Bearer ${service}`, "Content-Type": "application/json" };
  const call = async (method: string, path: string, body?: unknown) => {
    const res = await http(`${url}${path}`, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
    const text = await res.text();
    if (!res.ok) throw new Error(`${method} ${path}: ${res.status} ${text}`);
    return text ? JSON.parse(text) : null;
  };
  const rows: { bucket: string; path: string }[] = await call("GET", "/rest/v1/file_trash?select=bucket,path&order=at&limit=500");
  for (const bucket of new Set(rows.map((r) => r.bucket))) {
    const paths = rows.filter((r) => r.bucket === bucket).map((r) => r.path);
    // A file that is already gone is no error, so running twice is safe.
    // The row goes only after the file.
    for (let i = 0; i < paths.length; i += 50) { // short addresses
      const some = paths.slice(i, i + 50);
      await call("DELETE", `/storage/v1/object/${bucket}`, { prefixes: some });
      const list = some.map((p) => `"${p}"`).join(",");
      await call("DELETE", `/rest/v1/file_trash?bucket=eq.${bucket}&path=in.(${encodeURIComponent(list)})`);
    }
  }
  return rows.length;
}
