import { Router, Request, Response } from "express";
import { pool } from "../../db/pool";

export const scenariosRouter = Router();

// GET /api/v1/scenarios
scenariosRouter.get("/", async (req: Request, res: Response) => {
  const page = parseInt((req.query.page as string) ?? "1");
  const limit = Math.min(parseInt((req.query.limit as string) ?? "20"), 100);
  const offset = (page - 1) * limit;
  const publisher = req.query.publisher as string | undefined;

  let query = "SELECT * FROM scenarios";
  const params: unknown[] = [];

  if (publisher) {
    query += " WHERE publisher = $1";
    params.push(publisher);
  }

  query += ` ORDER BY registered_at DESC LIMIT $${params.length + 1} OFFSET $${params.length + 2}`;
  params.push(limit, offset);

  try {
    const result = await pool.query(query, params);
    res.json({ data: result.rows, page, limit });
  } catch (err) {
    res.status(500).json({ error: "Internal server error" });
  }
});

// GET /api/v1/scenarios/:publisher/:id
scenariosRouter.get("/:publisher/:id", async (req: Request, res: Response) => {
  const { publisher, id } = req.params;
  try {
    const result = await pool.query(
      "SELECT * FROM scenarios WHERE publisher = $1 AND scenario_id = $2",
      [publisher, id]
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Scenario not found" });
    }
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: "Internal server error" });
  }
});
