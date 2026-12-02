// Two tiny test helpers, so the tests need nothing from the internet.
export function assertEquals(actual: unknown, expected: unknown, msg = "") {
  const a = JSON.stringify(actual), e = JSON.stringify(expected);
  if (a !== e) throw new Error(`${msg} expected ${e}, got ${a}`);
}

export async function assertRejects<E extends Error>(
  f: () => Promise<unknown>,
  type: new (...args: never[]) => E,
): Promise<E> {
  try {
    await f();
  } catch (e) {
    if (e instanceof type) return e;
    throw new Error(`wrong error: ${e}`);
  }
  throw new Error("expected an error, got none");
}
