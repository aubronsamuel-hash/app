export async function healthz() {
  const res = await fetch("http://localhost:8001/healthz");
  if (!res.ok) {
    throw new Error("bad status");
  }
  return res.json();
}
