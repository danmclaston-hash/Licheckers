import { tidy } from "../_shared/tidy.ts";
import { assertEquals, assertRejects } from "./assert.ts";

const rows = Array.from({ length: 60 }, (_, i) => ({ bucket: "avatars", path: `u/${i}.jpg` }));

function server(storageStatus = 200) {
  const calls: string[] = [];
  const http = ((url: string, init: RequestInit) => {
    calls.push(`${init.method} ${new URL(url).pathname}`);
    if (init.method === "GET") return Promise.resolve(Response.json(rows));
    const status = url.includes("/storage/") ? storageStatus : 200;
    return Promise.resolve(new Response(status === 200 ? "[]" : "no", { status }));
  }) as typeof fetch;
  return { calls, http };
}

Deno.test("files go first, then their rows, in small groups", async () => {
  const s = server();
  assertEquals(await tidy("https://x.y", "k", s.http), 60);
  assertEquals(s.calls, [
    "GET /rest/v1/file_trash",
    "DELETE /storage/v1/object/avatars", "DELETE /rest/v1/file_trash",
    "DELETE /storage/v1/object/avatars", "DELETE /rest/v1/file_trash",
  ]);
});

Deno.test("a file that could not be deleted stays in the trash", async () => {
  const s = server(500);
  await assertRejects(() => tidy("https://x.y", "k", s.http), Error);
  assertEquals(s.calls.length, 2);
});
