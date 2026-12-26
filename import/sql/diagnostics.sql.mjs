import fs from 'fs'
import yaml from 'yaml'

const diagnostics = yaml.parse(fs.readFileSync('diagnostics.yaml', 'utf8')).diagnostics

/**
 * Template that builds the SQL view taking the YAML configuration into account
 */
const sql = `
CREATE OR REPLACE VIEW diagnostics_view AS
  SELECT
    diagnostic,
    title,
    description
  FROM (VALUES${Object.entries(diagnostics).map(([diagnostic, {title, description}]) => `
    ('${diagnostic}', '${title}', '${description}')`).join(',')}
  ) operator_data (diagnostic, title, description);

-- Use the view directly such that the query in the view can be updated
CREATE MATERIALIZED VIEW IF NOT EXISTS diagnostics AS
  SELECT
    *
  FROM
    diagnostics_view;

CREATE INDEX IF NOT EXISTS diagnostics_diagnostic
  ON diagnostics
    USING btree(diagnostic);
`

console.log(sql);
