import express, { Application } from "express";
import { scenariosRouter } from "./routes/scenarios";

export function createApp(): Application {
  const app = express();
  app.use(express.json());

  // Health check
  app.get("/health", (_req, res) => {
    res.json({ status: "ok" });
  });

  // Scenarios API
  app.use("/api/v1/scenarios", scenariosRouter);

  return app;
}
