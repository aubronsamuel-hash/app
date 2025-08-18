import { useEffect, useState } from "react";
import { healthz } from "./api";

export default function App() {
  const [status, setStatus] = useState<string>("loading");

  useEffect(() => {
    healthz()
      .then((res) => setStatus(res.status))
      .catch(() => setStatus("error"));
  }, []);

  return <div>Backend status: {status}</div>;
}
