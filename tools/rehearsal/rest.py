"""A stand-in for the parts of Supabase the game server and the app use, over a
throw-away Postgres with the real migrations. Only for rehearsals.

  rest.py "host=/tmp/pgt port=5499 user=postgres dbname=..." PORT

The sign-in token of a player is "user:<uuid>". POST /trouble {"delay": 2,
"fail": 0.3} makes every answer slow and some of them fail, POST /sql runs a
statement as the owner of the database."""
import json
import random
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qsl, urlsplit

import psycopg
from psycopg import sql
from psycopg.types.json import Jsonb

DB, PORT = sys.argv[1], int(sys.argv[2])
trouble = {"delay": 0.0, "fail": 0.0}
local = threading.local()


def db():
    if getattr(local, "c", None) is None or local.c.closed:
        local.c = psycopg.connect(DB)
    return local.c


def filters(query):
    parts, values = [], []
    for name, cond in query:
        if name in ("select", "on_conflict", "limit", "order"):
            continue
        op, _, value = cond.partition(".")
        column = sql.Identifier(name)
        if op == "in":
            parts.append(sql.SQL("{}::text = any(%s)").format(column))
            values.append(value.strip("()").split(","))
        else:
            sign = {"eq": "=", "lt": "<", "gt": ">"}[op]
            parts.append(sql.SQL("{} " + sign + " %s").format(column))
            values.append(value)
    where = sql.SQL(" where ") + sql.SQL(" and ").join(parts) if parts else sql.SQL("")
    return where, values


class Rest(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *_):
        pass

    def reply(self, code, body=None):
        data = b"" if body is None else json.dumps(body, default=str).encode()
        self.send_response(code)
        self.send_header("content-type", "application/json")
        self.send_header("content-length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def handle_any(self):
        url = urlsplit(self.path)
        query = parse_qsl(url.query)
        size = int(self.headers.get("content-length") or 0)
        body = json.loads(self.rfile.read(size)) if size else None
        if url.path == "/trouble":
            trouble.update(body)
            return self.reply(200, trouble)
        token = (self.headers.get("authorization") or "").removeprefix("Bearer ")
        user = token.removeprefix("user:") if token.startswith("user:") else None
        if url.path == "/auth/v1/user":
            return self.reply(200, {"id": user}) if user else self.reply(401)
        server = token == "service"
        if server:
            time.sleep(trouble["delay"])
            if random.random() < trouble["fail"]:
                return self.reply(503, {"message": "rehearsed failure"})
        try:
            with db().transaction(), db().cursor() as c:
                if url.path == "/sql":
                    c.execute(body["sql"])
                    return self.reply(200, c.fetchall() if c.description else None)
                role = "service_role" if server else "authenticated" if user else "anon"
                c.execute("select set_config('role', %s, true), set_config('request.jwt.claim.sub', %s, true)",
                          (role, user or ""))
                out = self.run(c, url.path.removeprefix("/rest/v1/"), query, body)
                # An answer can also get lost after the work was done.
                if server and random.random() < trouble["fail"]:
                    return self.reply(503, {"message": "answer lost"})
            self.reply(200, out)
        except psycopg.Error as e:
            self.reply(400, {"message": str(e).splitlines()[0]})

    def run(self, c, path, query, body):
        if path.startswith("rpc/"):
            names = list(body or {})
            args = sql.SQL(", ").join(sql.SQL("{} => %s").format(sql.Identifier(n)) for n in names)
            values = [Jsonb(v) if isinstance(v, (dict, list)) and n != "p_prizes" else v
                      for n, v in (body or {}).items()]
            c.execute(sql.SQL("select public.{}({})").format(sql.Identifier(path[4:]), args), values)
            return c.fetchone()[0]
        table = sql.Identifier(path)
        where, values = filters(query)
        q = dict(query)
        if self.command == "GET":
            columns = sql.SQL("*") if q.get("select", "*") == "*" else sql.SQL(", ").join(
                sql.Identifier(x) for x in q["select"].split(","))
            c.execute(sql.SQL("select to_jsonb(x) from (select {} from public.{}{}) x").format(
                columns, table, where), values)
            return [r[0] for r in c.fetchall()]
        names = sql.SQL(", ").join(map(sql.Identifier, body))
        if self.command == "PATCH":
            c.execute(sql.SQL("update public.{} t set ({}) = (select {} from jsonb_populate_record(null::public.{}, %s)){}")
                      .format(table, names, names, table, where), [Jsonb(body), *values])
            return None
        prefer = self.headers.get("prefer") or ""
        conflict = sql.SQL("")
        if "ignore-duplicates" in prefer:
            conflict = sql.SQL(" on conflict do nothing")
        elif "merge-duplicates" in prefer:
            c.execute("""select a.attname from pg_index i join pg_attribute a
                on a.attrelid = i.indrelid and a.attnum = any(i.indkey)
                where i.indisprimary and i.indrelid = %s::regclass""", ("public." + path,))
            key = sql.SQL(", ").join(sql.Identifier(r[0]) for r in c.fetchall())
            conflict = sql.SQL(" on conflict ({}) do update set ({}) = row({})").format(
                key, names, sql.SQL(", ").join(
                    sql.SQL("excluded.{}").format(sql.Identifier(n)) for n in body))
        c.execute(sql.SQL("insert into public.{} ({}) select {} from jsonb_populate_record(null::public.{}, %s){}")
                  .format(table, names, names, table, conflict), [Jsonb(body)])
        return None

    do_GET = do_POST = do_PATCH = handle_any


# The game server is stopped in the middle of questions on purpose.
ThreadingHTTPServer.handle_error = lambda *_: None
ThreadingHTTPServer(("127.0.0.1", PORT), Rest).serve_forever()
