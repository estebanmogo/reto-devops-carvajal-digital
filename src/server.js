import express from "express";
import path from "node:path";
import { fileURLToPath } from "node:url";

const app = express();
const port = Number(process.env.PORT || 3000);
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const publicDir = path.join(__dirname, "..", "public");

async function fetchJson(url) {
  const response = await fetch(url, {
    headers: {
      Accept: "application/json"
    },
    signal: AbortSignal.timeout(8000)
  });

  if (!response.ok) {
    throw new Error(`Upstream request failed with status ${response.status}`);
  }

  return response.json();
}

app.use(express.static(publicDir));

app.get("/health", (_request, response) => {
  response.json({
    status: "ok",
    uptime: Math.round(process.uptime()),
    timestamp: new Date().toISOString()
  });
});

app.get("/api/joke", async (_request, response) => {
  try {
    const payload = await fetchJson("https://v2.jokeapi.dev/joke/Programming?safe-mode&type=single,twopart");
    const joke = payload.type === "twopart"
      ? `${payload.setup} ${payload.delivery}`
      : payload.joke;

    response.json({
      category: payload.category,
      type: payload.type,
      joke
    });
  } catch (error) {
    response.status(502).json({
      error: "No fue posible consultar JokeAPI.",
      details: error instanceof Error ? error.message : "Unknown error"
    });
  }
});

app.get("/api/fox", async (_request, response) => {
  try {
    const payload = await fetchJson("https://randomfox.ca/floof/");

    response.json({
      image: payload.image,
      link: payload.link
    });
  } catch (error) {
    response.status(502).json({
      error: "No fue posible consultar RandomFox.",
      details: error instanceof Error ? error.message : "Unknown error"
    });
  }
});

app.get(/.*/, (_request, response) => {
  response.sendFile(path.join(publicDir, "index.html"));
});

app.listen(port, () => {
  console.log(`Server listening on http://localhost:${port}`);
});

